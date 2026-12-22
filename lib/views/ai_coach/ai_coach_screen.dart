import 'dart:async';
import 'dart:typed_data';
import 'package:firebase_ai/firebase_ai.dart' show FinishReason;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/firestore_service.dart';
import '../../services/gamification_service.dart';
import '../../utils/coach_response_parser.dart';
import '../../utils/problem_image.dart';
import '../../utils/usage_limits.dart';
import '../../widgets/coach_cards.dart';
import '../../widgets/gamification_sync.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/quick_check_card.dart' show shouldAwardQuizAnswerXp;
import '../../widgets/waitlist_dialog.dart';

/// What [CoachSession.input] should store for a submission, given the text
/// the student typed and whether a problem photo was attached. A photo's
/// bytes never reach [CoachSession] (see [AiCoachService.streamResponse]),
/// so a photo submission is stored as the placeholder "Photo problem",
/// plus the typed note after a colon if the student also wrote one.
/// A text-only submission is stored exactly as typed, unchanged.
String buildCoachSessionInput({
  required String typedInput,
  required bool hasImage,
}) {
  if (!hasImage) return typedInput;
  final note = typedInput.trim();
  return note.isEmpty ? 'Photo problem' : 'Photo problem: $note';
}

/// Handles one Quick check tap for [sessionId]: persists the chosen answer
/// first (so the one-attempt rule survives a reload or a history tile
/// being collapsed and reopened), and only once that write has actually
/// succeeded does it consider awarding XP — never on a write that failed,
/// since the student would otherwise be able to retry into an award by
/// reloading right after a failed persist. XP itself is only granted when
/// the choice was correct and this question's index has never been
/// awarded before (per [alreadyAwardedIndexes], not local widget state, so
/// a remount can never double-award). [onAwarded] lets the caller update
/// its own local bookkeeping (needed for the live, not-yet-streamed-to-
/// history answer, which has no Firestore snapshot listener to react to
/// the write) — history rows pass null since they get their update for
/// free from the session document's own snapshot stream.
Future<void> _recordQuizAnswer(
  WidgetRef ref, {
  required String? sessionId,
  required int questionIndex,
  required int chosenIndex,
  required bool isCorrect,
  required Set<int> alreadyAwardedIndexes,
  void Function(int questionIndex)? onAwarded,
}) async {
  if (sessionId == null) return;
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  final fs = ref.read(firestoreServiceProvider);
  try {
    await fs.recordQuizAnswer(uid, sessionId, questionIndex, chosenIndex);
  } catch (e) {
    FirestoreService.logError('recordQuizAnswer', e);
    return; // Answer write failed: show it locally, but never award XP.
  }
  if (!shouldAwardQuizAnswerXp(
    isCorrect: isCorrect,
    alreadyAwarded: alreadyAwardedIndexes.contains(questionIndex),
  )) {
    return;
  }
  try {
    await fs.addXp(uid, Gamification.xpPerQuickCheck);
    await fs.markCoachSessionQuestionXpAwarded(uid, sessionId, questionIndex);
    onAwarded?.call(questionIndex);
    showCelebrationToast(
      'Quick check correct, +10 XP!',
      icon: Icons.bolt_rounded,
    );
  } catch (e) {
    FirestoreService.logError('markCoachSessionQuestionXpAwarded', e);
  }
}

/// Handles one "I still don't get it" tap: checks the `stepHelp` monthly
/// limit BEFORE calling Gemini (throwing [FeatureLimitReachedException] if
/// it's already reached, which [StepHelpBlock] catches to show its gate
/// message instead of a generic failure), then only increments the usage
/// counter AFTER a successful re-explanation — never on a failed call, so
/// a flaky request never costs the student one of their monthly uses.
/// Shared by the live answer and by history rows, both of which supply a
/// [WidgetRef] but no Firestore dependency of their own inside
/// [StepHelpBlock] itself.
Future<String> _requestStepHelp(
  WidgetRef ref, {
  required String originalProblem,
  required String stepTitle,
  required String stepBody,
}) async {
  final isPaid = ref.read(entitlementPlanProvider).valueOrNull == 'strategic';
  if (!isPaid) {
    final limit = resolveFeatureLimit(
      'stepHelp',
      ref.read(limitsConfigProvider).valueOrNull,
    );
    final used = ref.read(stepHelpUsageCountProvider).valueOrNull ?? 0;
    if (remainingSessions(limit: limit, used: used) <= 0) {
      throw FeatureLimitReachedException();
    }
  }

  final explanation = await ref
      .read(aiCoachServiceProvider)
      .explainStepDifferently(
        originalProblem: originalProblem,
        stepTitle: stepTitle,
        stepBody: stepBody,
        configLimits: ref.read(limitsConfigProvider).valueOrNull,
      );

  final uid = ref.read(currentUidProvider);
  if (uid != null) {
    try {
      await ref.read(firestoreServiceProvider).incrementUsage(uid, 'stepHelp');
    } catch (e) {
      FirestoreService.logError('incrementUsage(stepHelp)', e);
    }
  }
  return explanation;
}

class AICoachScreen extends ConsumerStatefulWidget {
  const AICoachScreen({super.key});

  @override
  ConsumerState<AICoachScreen> createState() => _AICoachScreenState();
}

class _AICoachScreenState extends ConsumerState<AICoachScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _responseBuffer = StringBuffer();
  // Key on the response area's KeyedSubtree, used to scroll its top edge
  // just under the fixed page header once, for Problem Breakdown. See
  // _scrollResponseAreaIntoView.
  final _responseAreaKey = GlobalKey();

  CoachMode _mode = CoachMode.essay;
  bool _isInitializing = false; // submitted, awaiting first chunk
  bool _isStreaming = false; // first chunk received, still receiving
  String _streamedText = '';
  String? _error;
  bool _saved = false;

  // Parsed only once the stream has finished (parsing partial JSON mid
  // stream is never valid). Also carries the validated quick check and
  // Problem Breakdown sections, if any.
  CoachParsedResponse? _parsed;
  // Bumped on every submission so the quick check card gets a fresh key and
  // never carries stale tap state over from a previous answer.
  int _answerSeq = 0;
  // Generated up front (before the Firestore write resolves) so the Quick
  // check card always has a session id to tag its XP award to, even if the
  // student answers before the save finishes.
  String? _pendingSessionId;

  // The live answer has no Firestore snapshot listener of its own (unlike
  // a history row, which re-renders from the live coachSessionsStream), so
  // these mirror its persisted quiz state locally for the current answer
  // only, reset on every new submission.
  final Map<int, int> _liveQuizAnswers = {};
  final Set<int> _liveAwardedIndexes = {};
  // The original problem text for the live answer, so a "I still don't get
  // it" request can send it along with the one step being re-explained.
  String _submittedInput = '';
  // Whether the current/last submission included a problem photo, so
  // _persistSession can store the "Photo problem" placeholder (see
  // buildCoachSessionInput) instead of the raw typed text, without any
  // image-picking UI needing to exist yet.
  bool _submittedHasImage = false;
  // A problem photo the student has picked and is ready to submit, or
  // null when none is attached. Lives only in this screen's state: never
  // logged, never put in a provider that outlives this screen, and
  // cleared on Remove, when submit starts, when the mode switches away
  // from Problem Breakdown, and in dispose (see _clearPhoto, _removeImage,
  // _submit, and the mode selector's onSelect below).
  PreparedProblemImage? _pendingImage;
  // True only while ProblemImagePicker.pickAndPrepare is in flight, so the
  // photo button and submit can be disabled and a "Reading your photo..."
  // row shown in their place.
  bool _isPickingImage = false;
  // The calm inline message to show for the last pick attempt's failure,
  // or null. Cleared whenever a new pick starts or the photo is removed.
  String? _imageError;
  // Set only for Problem Breakdown when the stream's final finish reason
  // was maxTokens, so the response area can show a calm "cut short" notice
  // under the otherwise fully-visible partial answer. Never set for Essay
  // Feedback, and never changes what is actually shown: the full streamed
  // text is kept either way.
  bool _truncated = false;

  StreamSubscription<String>? _sub;
  // Removes the browser "paste" listener registered in initState (web
  // only; a no-op callback everywhere else — see
  // clipboard_paste_listener.dart).
  void Function()? _cancelPasteListener;

  @override
  void initState() {
    super.initState();
    _cancelPasteListener = ref.read(pasteImageListenerProvider)(
      canHandle: () =>
          _mode == CoachMode.problem &&
          !_isInitializing &&
          !_isStreaming &&
          !_isPickingImage,
      onImage: (bytes) => _handlePastedImage(bytes),
    );
  }

  @override
  void dispose() {
    _cancelPasteListener?.call();
    _sub?.cancel();
    _pendingImage = null;
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ─── Submit ───────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_isInitializing || _isStreaming || _isPickingImage) {
      return; // guard double taps
    }

    final input = _inputController.text.trim();
    // Only Problem Breakdown ever has a photo attached (see _PhotoSection,
    // shown only for that mode): essay mode always submits with image null.
    final image = _mode == CoachMode.problem ? _pendingImage : null;
    if (input.isEmpty && image == null) {
      _showEmptyInputSnack();
      return;
    }

    if (_isGatedNow()) return; // checked again, in case of a stale rebuild

    _sub?.cancel();
    _responseBuffer.clear();

    final uid = ref.read(currentUidProvider);
    setState(() {
      _streamedText = '';
      _isInitializing = true;
      _isStreaming = false;
      _error = null;
      _saved = false;
      _parsed = null;
      _answerSeq++;
      _liveQuizAnswers.clear();
      _liveAwardedIndexes.clear();
      _submittedInput = input;
      _submittedHasImage = image != null;
      _truncated = false;
      // The photo is only ever needed for the one call being kicked off
      // right below (captured above in [image]); once a submission
      // starts, this screen stops holding onto its bytes at all.
      _pendingImage = null;
      _imageError = null;
      _pendingSessionId = uid == null
          ? null
          : ref.read(firestoreServiceProvider).newCoachSessionId(uid);
    });

    // Problem Breakdown: scroll once so the top of the response area (its
    // header and the Key idea card) lands just under the page header, then
    // leave the student to read down and tap "Next step" themselves.
    // Essay Feedback: keep following the bottom as text streams in, since
    // it is one continuous block of feedback with no steps to click
    // through, the same way a chat message is read as it arrives.
    if (_mode == CoachMode.problem) {
      _scrollResponseAreaIntoView();
    } else {
      _scrollAfterFrame();
    }

    _sub = ref
        .read(aiCoachServiceProvider)
        .streamResponse(
          _mode,
          input,
          configLimits: ref.read(limitsConfigProvider).valueOrNull,
          image: image,
          onFinishReason: (reason) {
            if (_mode == CoachMode.problem &&
                reason == FinishReason.maxTokens &&
                mounted) {
              setState(() => _truncated = true);
            }
          },
        )
        .listen(
          (chunk) {
            _responseBuffer.write(chunk);
            setState(() {
              _streamedText = _responseBuffer.toString();
              _isInitializing = false;
              _isStreaming = true;
            });
            // Only Essay Feedback follows the bottom chunk by chunk; a
            // Problem Breakdown answer was already scrolled into view once
            // above and must not keep chasing the growing bottom edge.
            if (_mode == CoachMode.essay) _scrollToBottom();
          },
          onDone: () {
            final full = _responseBuffer.toString();
            setState(() {
              // A stream that never yields a chunk (for example every
              // candidate came back blocked, see AiCoachService.streamResponse)
              // would otherwise leave _isInitializing stuck true forever,
              // showing "Connecting to Gemini..." with no way out: this is
              // the normal completion path, not just the
              // streaming-already-started one.
              _isInitializing = false;
              _isStreaming = false;
              if (full.isEmpty) {
                // Nothing to parse or show as a response: tell the student
                // plainly rather than leaving an empty card or a stuck
                // spinner. _persistSession below already never saves or
                // charges a session for an empty response.
                _error =
                    'I could not produce an answer for that. Please try '
                    'again or rephrase.';
              } else {
                _parsed = parseCoachResponse(full);
              }
            });
            _persistSession(input, full);
          },
          onError: (Object e) {
            setState(() {
              _isInitializing = false;
              _isStreaming = false;
              _error = _friendlyError(e);
            });
          },
          cancelOnError: true,
        );
  }

  void _stop() {
    _sub?.cancel();
    final full = _responseBuffer.toString();
    setState(() {
      _isStreaming = false;
      if (full.isNotEmpty) _parsed = parseCoachResponse(full);
    });
    if (full.isNotEmpty) {
      _persistSession(_inputController.text.trim(), full);
    }
  }

  // Whether the user is currently out of free AI Coach sessions this month,
  // re-derived at call time (rather than trusting the last build) so a
  // double tap right as the gate flips cannot slip a request through.
  bool _isGatedNow() {
    final isPaid = ref.read(entitlementPlanProvider).valueOrNull == 'strategic';
    if (isPaid) return false;
    final limit = resolveFeatureLimit(
      'aiCoach',
      ref.read(limitsConfigProvider).valueOrNull,
    );
    final used = ref.read(aiCoachUsageCountProvider).valueOrNull ?? 0;
    return remainingSessions(limit: limit, used: used) <= 0;
  }

  Future<void> _persistSession(String input, String response) async {
    // An unreadable-photo response is shown as a notice (see
    // _UnreadableNotice) but is never saved, never counted as a used
    // session, and never awarded XP: the student gets nothing useful back,
    // so none of that should be spent on it.
    if (response.isEmpty || isUnreadableResponse(response)) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final sessionId =
        _pendingSessionId ??
        ref.read(firestoreServiceProvider).newCoachSessionId(uid);
    try {
      await ref
          .read(firestoreServiceProvider)
          .saveCoachSession(
            uid,
            sessionId,
            CoachSession(
              mode: _mode,
              input: buildCoachSessionInput(
                typedInput: input,
                hasImage: _submittedHasImage,
              ),
              response: response,
              timestamp: DateTime.now(),
            ),
          );
      final fs = ref.read(firestoreServiceProvider);
      await fs.addXp(uid, Gamification.xpPerCoachSession);
      await maybeAwardBonusXp(fs, uid);
      // Increment the monthly session counter only after a successful,
      // already-saved response, so a failed AI call never costs a session.
      try {
        await fs.incrementUsage(uid, 'aiCoach');
      } catch (e) {
        FirestoreService.logError('incrementUsage(aiCoach)', e);
      }
      if (mounted) setState(() => _saved = true);
    } catch (e) {
      FirestoreService.logError('saveCoachSession', e);
    }
  }

  void _showEmptyInputSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Please enter text before submitting.'),
        backgroundColor: AppColors.surfaceBright,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─── Photo (Problem Breakdown only) ────────────────────────────────────────

  Future<void> _pickPhoto() async {
    setState(() {
      _isPickingImage = true;
      _imageError = null;
    });
    PreparedProblemImage? image;
    String? error;
    try {
      image = await ref.read(problemImagePickerProvider).pickAndPrepare();
    } on ProblemImageException catch (e) {
      error = _photoErrorMessage(e.reason);
      final detail = e.detail;
      if (detail != null) debugPrint('photo pick failed: $detail');
    } catch (e) {
      final detail = e.toString();
      debugPrint(
        'photo pick failed: ${e.runtimeType}: '
        '${detail.substring(0, detail.length < 120 ? detail.length : 120)}',
      );
      error = 'Something went wrong with that photo. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      _isPickingImage = false;
      // A null image with no error means the student cancelled the
      // picker: show nothing, same as before they tapped the button.
      if (image != null) _pendingImage = image;
      _imageError = error;
    });
  }

  /// Handles an image pasted with Ctrl+V/Cmd+V (see
  /// clipboard_paste_listener.dart's canHandle gate, checked again here
  /// since a little time passes between that synchronous check and these
  /// bytes finishing their async read off the clipboard). Runs the same
  /// prepareProblemImage pipeline, with the same state and error handling,
  /// as [_pickPhoto]: same limits, same calm messages, replaces any photo
  /// already attached.
  Future<void> _handlePastedImage(Uint8List bytes) async {
    if (_mode != CoachMode.problem ||
        _isInitializing ||
        _isStreaming ||
        _isPickingImage) {
      return;
    }
    setState(() {
      _isPickingImage = true;
      _imageError = null;
    });
    PreparedProblemImage? image;
    String? error;
    try {
      image = await prepareProblemImage(bytes);
    } on ProblemImageException catch (e) {
      error = _photoErrorMessage(e.reason);
      final detail = e.detail;
      if (detail != null) debugPrint('photo paste failed: $detail');
    } catch (e) {
      final detail = e.toString();
      debugPrint(
        'photo paste failed: ${e.runtimeType}: '
        '${detail.substring(0, detail.length < 120 ? detail.length : 120)}',
      );
      error = 'Something went wrong with that photo. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      _isPickingImage = false;
      if (image != null) _pendingImage = image;
      _imageError = error;
    });
  }

  void _removeImage() {
    setState(() {
      _pendingImage = null;
      _imageError = null;
    });
  }

  static String _photoErrorMessage(ProblemImageReason reason) {
    switch (reason) {
      case ProblemImageReason.tooLarge:
        return 'That photo is too large. Try a closer photo of just the problem.';
      case ProblemImageReason.unreadable:
        return 'I could not open that file. Please choose a JPEG or PNG photo.';
      case ProblemImageReason.tooSmall:
        return 'That photo is too small to read. Try a closer, larger photo.';
    }
  }

  static String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('permission') || msg.contains('403')) {
      return 'Firebase AI Logic is not enabled for this project.\n'
          'Enable it in the Firebase Console → AI Logic → Google AI backend.';
    }
    if (msg.contains('network') || msg.contains('SocketException')) {
      return 'Network error. Check your internet connection and try again.';
    }
    final truncated = msg.length < 120 ? msg : msg.substring(0, 120);
    debugPrint('coach stream failed: ${e.runtimeType}: $truncated');
    return 'Something went wrong. Please try again.';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scrollAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  // Brings the top edge of the response area (keyed by _responseAreaKey) to
  // the top of the scrollable viewport, which already sits just under the
  // fixed _Header (a separate Column sibling, not part of the scroll view),
  // so no extra offset math is needed. Used once per submission for
  // Problem Breakdown instead of following the bottom while content grows.
  void _scrollResponseAreaIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final responseContext = _responseAreaKey.currentContext;
      if (responseContext != null) {
        Scrollable.ensureVisible(
          responseContext,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          alignment: 0.0,
        );
      }
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(coachSessionsProvider);
    final bool busy = _isInitializing || _isStreaming;
    final bool hasResponse =
        _streamedText.isNotEmpty || _isInitializing || _error != null;

    final isPaid =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
    final limit = resolveFeatureLimit(
      'aiCoach',
      ref.watch(limitsConfigProvider).valueOrNull,
    );
    final used = ref.watch(aiCoachUsageCountProvider).valueOrNull ?? 0;
    final remaining = remainingSessions(limit: limit, used: used);
    final isGated = !isPaid && remaining <= 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(mode: _mode),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              // Extra bottom room so the floating mascot (bottom-right,
              // mounted above this screen) never overlaps the last card's
              // controls, such as "Show all steps".
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Mode selector
                  _ModeSelector(
                    selected: _mode,
                    enabled: !busy && !isGated && !_isPickingImage,
                    onSelect: (m) => setState(() {
                      _mode = m;
                      _streamedText = '';
                      _responseBuffer.clear();
                      _error = null;
                      _saved = false;
                      _parsed = null;
                      // A picked photo only ever makes sense for Problem
                      // Breakdown: dropped on every mode switch, including
                      // a no-op tap on the already-selected mode.
                      _pendingImage = null;
                      _imageError = null;
                    }),
                  ),
                  const SizedBox(height: 20),

                  if (isGated)
                    _SessionGate(limit: limit)
                  else ...[
                    if (!isPaid) ...[
                      _RemainingSessionsNote(remaining: remaining, limit: limit),
                      const SizedBox(height: 12),
                    ],
                    // Input
                    _InputField(
                      controller: _inputController,
                      mode: _mode,
                      enabled: !busy,
                    ),
                    if (_mode == CoachMode.problem) ...[
                      const SizedBox(height: 10),
                      _PhotoSection(
                        enabled: !busy,
                        isPicking: _isPickingImage,
                        image: _pendingImage,
                        error: _imageError,
                        onPick: _pickPhoto,
                        onRemove: _removeImage,
                      ),
                    ],
                    const SizedBox(height: 8),
                    const _SafetyNote(),
                    const SizedBox(height: 16),

                    // Submit / Stop
                    _SubmitButton(
                      isInitializing: _isInitializing,
                      isStreaming: _isStreaming,
                      disabled: _isPickingImage,
                      mode: _mode,
                      onSubmit: _submit,
                      onStop: _stop,
                    ),
                  ],

                  // Response area
                  if (hasResponse) ...[
                    const SizedBox(height: 28),
                    KeyedSubtree(
                      key: _responseAreaKey,
                      child: AICoachResponseArea(
                        text: _streamedText,
                        mode: _mode,
                        isInitializing: _isInitializing,
                        isStreaming: _isStreaming,
                        error: _error,
                        saved: _saved,
                        parsed: _parsed,
                        answerSeq: _answerSeq,
                        sessionId: _pendingSessionId,
                        quizAnswers: _liveQuizAnswers,
                        awardedIndexes: _liveAwardedIndexes,
                        onQuizAnswered: (i, chosen) =>
                            setState(() => _liveQuizAnswers[i] = chosen),
                        onQuizAwarded: (i) =>
                            setState(() => _liveAwardedIndexes.add(i)),
                        originalProblem: _submittedInput,
                        truncated: _truncated,
                      ),
                    ),
                  ],

                  // Session history
                  const SizedBox(height: 40),
                  sessionsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (err, st) => const SizedBox.shrink(),
                    data: (sessions) => sessions.isEmpty
                        ? const SizedBox.shrink()
                        : _SessionHistory(
                            sessions: sessions,
                            onDelete: (s) async {
                              final uid = ref.read(currentUidProvider);
                              if (uid == null || s.id == null) return;
                              await ref
                                  .read(firestoreServiceProvider)
                                  .deleteCoachSession(uid, s.id!);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final CoachMode mode;
  const _Header({required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: mode == CoachMode.essay
                    ? [AppColors.violet, AppColors.primary]
                    : [AppColors.teal, AppColors.emerald],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              mode == CoachMode.essay
                  ? Icons.edit_document
                  : Icons.calculate_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reasoning Coach',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  'Powered by Gemini · Firebase AI Logic',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Mode selector ────────────────────────────────────────────────────────────

class _ModeSelector extends StatelessWidget {
  final CoachMode selected;
  final bool enabled;
  final ValueChanged<CoachMode> onSelect;

  const _ModeSelector({
    required this.selected,
    required this.enabled,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModeButton(
            label: 'Essay Feedback',
            icon: Icons.edit_document,
            mode: CoachMode.essay,
            selected: selected,
            enabled: enabled,
            onTap: () => onSelect(CoachMode.essay),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ModeButton(
            label: 'Problem Breakdown',
            icon: Icons.calculate_rounded,
            mode: CoachMode.problem,
            selected: selected,
            enabled: enabled,
            onTap: () => onSelect(CoachMode.problem),
          ),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final CoachMode mode;
  final CoachMode selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.mode,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  Color get _accent =>
      mode == CoachMode.essay ? AppColors.violet : AppColors.teal;
  bool get _active => selected == mode;

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: _active ? _accent.withAlpha(30) : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _active ? _accent.withAlpha(120) : AppColors.border,
              width: _active ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: _active ? _accent : AppColors.textMuted,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    color: _active ? _accent : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: _active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Input field ──────────────────────────────────────────────────────────────

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final CoachMode mode;
  final bool enabled;

  const _InputField({
    required this.controller,
    required this.mode,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final hint = mode == CoachMode.essay
        ? 'Paste your essay, thesis paragraph, or introduction here…\n\n'
              'The coach will score your thesis, logic, evidence, and originality '
              'against the John Locke Institute standard, and give you specific, '
              'actionable improvements without rewriting a word for you.'
        : 'Enter your Olympiad problem here (math or physics)…\n\n'
              'The coach will classify it, sketch the solution path step by step, '
              'surface the key insight as a guiding question, and flag common traps, '
              'without giving you the final answer.';

    return TextField(
      controller: controller,
      enabled: enabled,
      maxLines: 10,
      minLines: 6,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.6),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.textMuted,
          fontSize: 13,
          height: 1.6,
        ),
        filled: true,
        fillColor: enabled ? AppColors.surfaceElevated : AppColors.surface,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
    );
  }
}

// ─── Safety note ──────────────────────────────────────────────────────────────

class _SafetyNote extends StatelessWidget {
  const _SafetyNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 12,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'This tool gives academic feedback, not counseling. If you\'re '
              'struggling, please talk to a trusted adult or counselor — or '
              'find a helpline at findahelpline.com.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Photo picker (Problem Breakdown only) ─────────────────────────────────────

/// Shown only while [_AICoachScreenState]'s mode is Problem Breakdown.
/// Exactly one of the "Add a photo" button, a "Reading your photo..." row,
/// or the preview card is visible at a time, followed by an inline error
/// (if the last pick attempt failed) and the always-visible privacy
/// notice.
class _PhotoSection extends StatelessWidget {
  final bool enabled;
  final bool isPicking;
  final PreparedProblemImage? image;
  final String? error;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _PhotoSection({
    required this.enabled,
    required this.isPicking,
    required this.image,
    required this.error,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final showPasteHint = MediaQuery.sizeOf(context).width >= 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPicking)
          const _PhotoReadingRow()
        else if (image != null)
          _PhotoPreviewCard(image: image!, enabled: enabled, onRemove: onRemove)
        else ...[
          _AddPhotoButton(enabled: enabled, onTap: onPick),
          if (showPasteHint) ...[
            const SizedBox(height: 4),
            Text(
              'You can also paste a screenshot with Ctrl+V.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ],
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: TextStyle(
              color: AppColors.rose,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 8),
        const _PhotoPrivacyNotice(),
      ],
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _AddPhotoButton({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Add a photo of the problem',
      child: Semantics(
        button: true,
        enabled: enabled,
        label: 'Add a photo of the problem',
        child: ClickableCursor(
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_a_photo_rounded,
                    size: 15,
                    color: enabled ? AppColors.teal : AppColors.textMuted,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Add a photo',
                    style: TextStyle(
                      color: enabled
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoReadingRow extends StatelessWidget {
  const _PhotoReadingRow();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Reading your photo',
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Reading your photo...',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPreviewCard extends StatelessWidget {
  final PreparedProblemImage image;
  final bool enabled;
  final VoidCallback onRemove;

  const _PhotoPreviewCard({
    required this.image,
    required this.enabled,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Photo ready',
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  image.bytes,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Photo ready',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Tooltip(
              message: 'Remove photo',
              child: Semantics(
                button: true,
                enabled: enabled,
                label: 'Remove photo',
                child: ClickableCursor(
                  child: GestureDetector(
                    onTap: enabled ? onRemove : null,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: enabled ? AppColors.textMuted : AppColors.border,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Photo privacy notice ───────────────────────────────────────────────────

class _PhotoPrivacyNotice extends StatelessWidget {
  const _PhotoPrivacyNotice();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 12,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Photograph only the problem itself. Leave out faces, names, '
              'student IDs and any other personal information. The photo is '
              'not saved, but it is sent to Google to be read.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Submit / Stop button ─────────────────────────────────────────────────────

class _SubmitButton extends StatelessWidget {
  final bool isInitializing;
  final bool isStreaming;
  // True while a photo is still being picked/prepared: blocks a
  // submission without otherwise changing the button's busy/streaming
  // look, since picking is not itself "initializing" or "streaming".
  final bool disabled;
  final CoachMode mode;
  final VoidCallback onSubmit;
  final VoidCallback onStop;

  const _SubmitButton({
    required this.isInitializing,
    required this.isStreaming,
    this.disabled = false,
    required this.mode,
    required this.onSubmit,
    required this.onStop,
  });

  bool get _busy => isInitializing || isStreaming;

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: _busy
            ? (_isStreaming ? onStop : null)
            : (disabled ? null : onSubmit),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          decoration: BoxDecoration(
            gradient: _busy
                ? null
                : LinearGradient(
                    colors: mode == CoachMode.essay
                        ? [AppColors.violet, AppColors.primary]
                        : [AppColors.teal, AppColors.emerald],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
            color: _busy ? AppColors.surfaceElevated : null,
            borderRadius: BorderRadius.circular(13),
            border: _busy
                ? Border.all(
                    color: isStreaming
                        ? AppColors.rose.withAlpha(80)
                        : AppColors.border,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: _buildContent(),
        ),
      ),
    );
  }

  bool get _isStreaming => isStreaming;

  Widget _buildContent() {
    if (isInitializing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.textMuted,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Connecting to Gemini…',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }
    if (isStreaming) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stop_rounded, color: AppColors.rose, size: 18),
          SizedBox(width: 10),
          Text(
            'Stop generating',
            style: TextStyle(
              color: AppColors.rose,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }
    return Text(
      mode == CoachMode.essay
          ? 'Submit for Feedback'
          : 'Break Down This Problem',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Response area ────────────────────────────────────────────────────────────

class AICoachResponseArea extends ConsumerWidget {
  final String text;
  final CoachMode mode;
  final bool isInitializing;
  final bool isStreaming;
  final String? error;
  final bool saved;
  final CoachParsedResponse? parsed;
  final int answerSeq;
  final String? sessionId;
  final Map<int, int> quizAnswers;
  final Set<int> awardedIndexes;
  final void Function(int questionIndex, int chosenIndex) onQuizAnswered;
  final void Function(int questionIndex) onQuizAwarded;
  final String originalProblem;
  final bool truncated;

  const AICoachResponseArea({
    super.key,
    required this.text,
    required this.mode,
    required this.isInitializing,
    required this.isStreaming,
    required this.error,
    required this.saved,
    required this.parsed,
    required this.answerSeq,
    required this.sessionId,
    required this.quizAnswers,
    required this.awardedIndexes,
    required this.onQuizAnswered,
    required this.onQuizAwarded,
    required this.originalProblem,
    required this.truncated,
  });

  Color get _accent =>
      mode == CoachMode.essay ? AppColors.violet : AppColors.teal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: error != null
              ? AppColors.rose.withAlpha(80)
              : isStreaming
              ? _accent.withAlpha(100)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Toolbar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Icon(
                  error != null
                      ? Icons.error_outline_rounded
                      : Icons.auto_awesome_rounded,
                  size: 14,
                  color: error != null ? AppColors.rose : _accent,
                ),
                const SizedBox(width: 8),
                Text(
                  error != null
                      ? 'Error'
                      : isInitializing
                      ? 'Thinking…'
                      : isStreaming
                      ? 'Generating…'
                      : 'Response',
                  style: TextStyle(
                    color: error != null
                        ? AppColors.rose
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (isStreaming) _StreamingCursor(color: _accent),
                if (saved && !isStreaming)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withAlpha(20),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.emerald.withAlpha(60),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: AppColors.emerald,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Saved to history',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: error != null
                ? Text(
                    error!,
                    style: TextStyle(
                      color: AppColors.rose,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  )
                : isInitializing
                ? const _ThinkingDots()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAnswer(ref),
                      if (truncated && !isStreaming) ...[
                        const SizedBox(height: 14),
                        const _TruncatedNotice(),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  static const _answerStyle = TextStyle(
    // color set per-instance below via copyWith, kept here for fontSize/height
    fontSize: 13.5,
    height: 1.75,
  );

  Widget _buildAnswer(WidgetRef ref) {
    // Problem Breakdown: show a loading skeleton for the whole stream
    // instead of the raw markdown headings that used to flash on screen
    // before the finished cards took over. Essay Feedback is unaffected
    // and keeps streaming its live text as before. The skeleton only ever
    // shows while isStreaming is true, so it can never get stuck: an error
    // or an early stop both flip isStreaming to false before this is
    // reached, falling through to the error branch above or to whatever
    // text arrived below, exactly as already happened before this change.
    if (isStreaming && mode == CoachMode.problem) {
      return const _ProblemBreakdownSkeleton();
    }

    // While still streaming, hide anything from an open "```milestone-"
    // fence onward so the raw JSON never flashes on screen; the finished,
    // validated markdown only takes over once the stream has ended.
    final bool done = !isStreaming && parsed != null;

    if (done && parsed!.unreadableReason != null) {
      return _UnreadableNotice(reason: parsed!.unreadableReason!);
    }

    if (done && parsed!.breakdown != null) {
      final stepHelpPaid =
          ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
      final stepHelpLimit = resolveFeatureLimit(
        'stepHelp',
        ref.watch(limitsConfigProvider).valueOrNull,
      );
      final stepHelpUsed =
          ref.watch(stepHelpUsageCountProvider).valueOrNull ?? 0;
      final stepHelpRemaining = remainingSessions(
        limit: stepHelpLimit,
        used: stepHelpUsed,
      );
      return ProblemBreakdownView(
        breakdown: parsed!.breakdown!,
        quickCheck: parsed!.quickCheck,
        quickCheckKey: ValueKey(answerSeq),
        quickCheckAwardedIndexes: awardedIndexes,
        quickCheckAnswers: quizAnswers,
        onQuickCheckAnswer: (i, chosen) {
          onQuizAnswered(i, chosen);
          final correctIndex = parsed!.quickCheck!.questions[i].correctIndex;
          _recordQuizAnswer(
            ref,
            sessionId: sessionId,
            questionIndex: i,
            chosenIndex: chosen,
            isCorrect: chosen == correctIndex,
            alreadyAwardedIndexes: awardedIndexes,
            onAwarded: onQuizAwarded,
          );
        },
        stepHelpPaid: stepHelpPaid,
        stepHelpRemaining: stepHelpRemaining,
        stepHelpLimit: stepHelpLimit,
        onRequestStepHelp: (stepTitle, stepBody) => _requestStepHelp(
          ref,
          originalProblem: originalProblem,
          stepTitle: stepTitle,
          stepBody: stepBody,
        ),
      );
    }

    final displayText = done
        ? parsed!.displayMarkdown
        : stripOpenMilestoneFence(text);

    return SelectionArea(
      child: GptMarkdown(
        displayText,
        useDollarSignsForLatex: true,
        html: false,
        isStreaming: isStreaming,
        style: _answerStyle.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

/// Shown in place of the whole answer when a submitted photo could not be
/// read (the model's response started with "UNREADABLE:"). Uses the same
/// calm notice style as [_TruncatedNotice]: this is the model telling the
/// student what to fix, not an error from the app.
class _UnreadableNotice extends StatelessWidget {
  final String reason;
  const _UnreadableNotice({required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.photo_camera_back_rounded,
            size: 14,
            color: AppColors.gold,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              reason,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown under a Problem Breakdown answer whose stream ended at
/// maxOutputTokens. Nothing is discarded: this is a notice, not an error,
/// since the parts already shown above are complete.
class _TruncatedNotice extends StatelessWidget {
  const _TruncatedNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 14, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This answer was cut short because it was very long. The '
              'parts shown above are complete, but later parts may be '
              'missing. Try asking about the remaining parts separately.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreamingCursor extends StatefulWidget {
  final Color color;
  const _StreamingCursor({required this.color});

  @override
  State<_StreamingCursor> createState() => _StreamingCursorState();
}

class _StreamingCursorState extends State<_StreamingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 2,
        height: 14,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}

/// Loading placeholder shown for Problem Breakdown for the whole time its
/// answer streams, in place of the raw markdown headings that used to
/// flash on screen before the finished, colourful cards took over. Three
/// blocks echo the real card layout (amber for Key idea, violet x2 for two
/// steps, emerald for Result), each pulsing gently between two opacity
/// levels unless the platform has reduced motion enabled, in which case it
/// renders as a single static frame instead.
class _ProblemBreakdownSkeleton extends StatefulWidget {
  const _ProblemBreakdownSkeleton();

  @override
  State<_ProblemBreakdownSkeleton> createState() =>
      _ProblemBreakdownSkeletonState();
}

class _ProblemBreakdownSkeletonState extends State<_ProblemBreakdownSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  ).drive(Tween(begin: 0.45, end: 0.95));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _line(Color accent, double widthFactor, {double topGap = 0}) {
    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        alignment: Alignment.centerLeft,
        child: Container(
          height: 10,
          decoration: BoxDecoration(
            color: accent.withAlpha(130),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }

  Widget _block(Color accent, double height, List<double> lineWidths) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withAlpha(40),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(110), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < lineWidths.length; i++)
            _line(accent, lineWidths[i], topGap: i == 0 ? 0 : 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _controller.isAnimating ? _opacity.value : 0.7,
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Building your steps...',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _block(CoachCardTints.keyIdeaAccent, 76, [0.5, 0.85]),
          const SizedBox(height: 14),
          _block(CoachCardTints.steps, 64, [0.35, 0.8]),
          const SizedBox(height: 10),
          _block(CoachCardTints.steps, 64, [0.35, 0.65]),
          const SizedBox(height: 14),
          _block(CoachCardTints.result, 64, [0.4, 0.7]),
        ],
      ),
    );
  }
}

class _ThinkingDots extends StatefulWidget {
  const _ThinkingDots();

  @override
  State<_ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<_ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (i) => AnimatedBuilder(
          animation: _c,
          builder: (ctx, child) {
            final t = ((_c.value * 3) - i).clamp(0.0, 1.0);
            final opacity = (t < 0.5 ? t : 1 - t) * 2;
            return Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha((opacity * 200).toInt()),
                shape: BoxShape.circle,
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Session history ──────────────────────────────────────────────────────────

class _SessionHistory extends StatelessWidget {
  final List<CoachSession> sessions;
  final Future<void> Function(CoachSession) onDelete;

  const _SessionHistory({required this.sessions, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Recent Sessions'),
        ...sessions.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SessionTile(session: s, onDelete: () => onDelete(s)),
          ),
        ),
      ],
    );
  }
}

class _SessionTile extends ConsumerStatefulWidget {
  final CoachSession session;
  final VoidCallback onDelete;

  const _SessionTile({required this.session, required this.onDelete});

  @override
  ConsumerState<_SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends ConsumerState<_SessionTile> {
  bool _expanded = false;
  // Scrolled into view (top edge, with a little space above) only when
  // expanding, never when collapsing and never all the way to the bottom,
  // regardless of how tall the revealed Problem Breakdown content is.
  final _tileKey = GlobalKey();

  void _toggleExpanded() {
    final expanding = !_expanded;
    setState(() => _expanded = expanding);
    if (!expanding) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tileContext = _tileKey.currentContext;
      if (tileContext != null) {
        Scrollable.ensureVisible(
          tileContext,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          alignment: 0.04,
        );
      }
    });
  }

  Color get _accent => widget.session.mode == CoachMode.essay
      ? AppColors.violet
      : AppColors.teal;

  String get _modeLabel => widget.session.mode == CoachMode.essay
      ? 'Essay Feedback'
      : 'Problem Breakdown';

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return GlassCard(
      key: _tileKey,
      borderColor: _accent.withAlpha(40),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                CategoryBadge(label: _modeLabel, color: _accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    session.input.length > 80
                        ? '${session.input.substring(0, 80)}…'
                        : session.input,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  DateFormat('d MMM').format(session.timestamp),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: _toggleExpanded,
                  child: Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: widget.onDelete,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppColors.rose,
                  ),
                ),
              ],
            ),
          ),

          // Expandable response
          if (_expanded) ...[
            Container(
              height: 1,
              color: AppColors.border,
              margin: const EdgeInsets.symmetric(horizontal: 14),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Builder(
                builder: (context) {
                  // Old plain-text sessions have no markdown/LaTeX/fence
                  // syntax and render unchanged. Newer Problem Breakdown
                  // sessions get the same colourful cards as the live
                  // answer, opened with every step already shown; a saved
                  // quick check stays tappable and still awards its XP
                  // exactly once (guarded by session.xpAwarded).
                  final parsed = parseCoachResponse(session.response);
                  if (parsed.breakdown != null) {
                    final stepHelpPaid =
                        ref.watch(entitlementPlanProvider).valueOrNull ==
                        'strategic';
                    final stepHelpLimit = resolveFeatureLimit(
                      'stepHelp',
                      ref.watch(limitsConfigProvider).valueOrNull,
                    );
                    final stepHelpUsed =
                        ref.watch(stepHelpUsageCountProvider).valueOrNull ??
                        0;
                    final stepHelpRemaining = remainingSessions(
                      limit: stepHelpLimit,
                      used: stepHelpUsed,
                    );
                    return ProblemBreakdownView(
                      breakdown: parsed.breakdown!,
                      quickCheck: parsed.quickCheck,
                      isHistory: true,
                      quickCheckAwardedIndexes: session.xpAwardedIndexes,
                      quickCheckAnswers: session.quizAnswers,
                      onQuickCheckAnswer: (i, chosen) {
                        final correctIndex =
                            parsed.quickCheck!.questions[i].correctIndex;
                        _recordQuizAnswer(
                          ref,
                          sessionId: session.id,
                          questionIndex: i,
                          chosenIndex: chosen,
                          isCorrect: chosen == correctIndex,
                          alreadyAwardedIndexes: session.xpAwardedIndexes,
                        );
                      },
                      stepHelpPaid: stepHelpPaid,
                      stepHelpRemaining: stepHelpRemaining,
                      stepHelpLimit: stepHelpLimit,
                      onRequestStepHelp: (stepTitle, stepBody) =>
                          _requestStepHelp(
                            ref,
                            originalProblem: session.input,
                            stepTitle: stepTitle,
                            stepBody: stepBody,
                          ),
                    );
                  }
                  return SelectionArea(
                    child: GptMarkdown(
                      parsed.displayMarkdown,
                      useDollarSignsForLatex: true,
                      html: false,
                      isStreaming: false,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        height: 1.7,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Remaining sessions note (free tier, not yet gated) ─────────────────────

class _RemainingSessionsNote extends StatelessWidget {
  final int remaining;
  final int limit;
  const _RemainingSessionsNote({required this.remaining, required this.limit});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$remaining of $limit sessions left this month.',
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Session gate (free tier limit) ──────────────────────────────────────────

class _SessionGate extends StatelessWidget {
  final int limit;
  const _SessionGate({required this.limit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withAlpha(80)),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(18),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withAlpha(70)),
            ),
            child: Icon(Icons.lock_rounded, color: AppColors.gold, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            "You've used your $limit free sessions this month.",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Strategic, with unlimited AI coaching sessions and the full '
            'intelligence layer, is planned at a founding price of '
            '\$39/month and is currently waitlist only.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ClickableCursor(
            child: GestureDetector(
              onTap: () => showWaitlistDialog(
                context,
                featureName: 'Unlimited AI Coaching',
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gold, AppColors.amber],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Join the Strategic waitlist',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
