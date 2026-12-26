import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

import '../../core/theme.dart';
import '../../models/sat_models.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../utils/sat_numeric_answer.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sat_figure.dart';
import 'sat_trademark_notice.dart';

enum _OptionVisualState { neutral, selected, correct, incorrect, dimmed }

/// The full-screen SAT lesson player at /sat/:unitId/:lessonId. Loads the
/// lesson from [satLessonProvider] and walks intro -> one question per
/// screen -> results, calling FirestoreService.recordSatAttempt exactly
/// once when the results screen is reached.
class SatLessonScreen extends ConsumerStatefulWidget {
  final String unitId;
  final String lessonId;

  const SatLessonScreen({
    required this.unitId,
    required this.lessonId,
    super.key,
  });

  @override
  ConsumerState<SatLessonScreen> createState() => _SatLessonScreenState();
}

class _SatLessonScreenState extends ConsumerState<SatLessonScreen> {
  bool _started = false;
  int _index = 0;
  String? _selectedOptionId;
  bool _checked = false;
  bool _answeredCorrectly = false;
  bool _hintRevealed = false;
  int _score = 0;
  bool _finished = false;
  bool _resultsRecorded = false;
  bool _xpAwarded = false;
  final TextEditingController _numericController = TextEditingController();

  // Each question's answer options in their shuffled, on-screen order for
  // this attempt. Built fresh on Start and on Retry (see _shuffleOptions),
  // then held stable for the rest of the attempt, including across Check
  // and Continue, so the letter badges never move under the student while
  // they are looking at a question.
  List<List<SatOption>>? _optionOrder;

  List<List<SatOption>> _shuffleOptions(SatLesson lesson) {
    final random = ref.read(satOptionShuffleRandomProvider);
    return [
      for (final question in lesson.questions)
        List<SatOption>.of(question.options)..shuffle(random),
    ];
  }

  void _selectOption(String optionId) {
    if (_checked) return;
    setState(() => _selectedOptionId = optionId);
  }

  void _check(SatQuestion question) {
    if (_checked) return;
    if (question.isNumeric) {
      final raw = _numericController.text;
      if (raw.trim().isEmpty) return;
      setState(() {
        _checked = true;
        _answeredCorrectly = isCorrectNumericAnswer(
          raw,
          question.numericAnswer!,
          alsoAccept: question.alsoAccept,
        );
        if (_answeredCorrectly) _score++;
      });
    } else {
      if (_selectedOptionId == null) return;
      setState(() {
        _checked = true;
        _answeredCorrectly = _selectedOptionId == question.correctOptionId;
        if (_answeredCorrectly) _score++;
      });
    }
  }

  void _continue(SatLesson lesson) {
    if (_index + 1 >= lesson.questions.length) {
      unawaited(_finishLesson(lesson));
    } else {
      setState(() {
        _index++;
        _selectedOptionId = null;
        _checked = false;
        _answeredCorrectly = false;
        _hintRevealed = false;
        _numericController.clear();
      });
    }
  }

  Future<void> _finishLesson(SatLesson lesson) async {
    // Guards against the Continue button being tapped twice in a row
    // (for example a fast double tap) from both recording the attempt a
    // second time and re-awarding XP.
    if (_resultsRecorded) return;
    _resultsRecorded = true;
    setState(() => _finished = true);

    final uid = ref.read(currentUidProvider);
    if (uid == null) return; // not signed in: nothing to save.

    final recordAttempt = ref.read(satRecordAttemptProvider);
    final xpAwarded = await recordAttempt(
      uid,
      lesson.id,
      score: _score,
      total: lesson.questions.length,
    );
    if (!mounted) return;
    setState(() => _xpAwarded = xpAwarded);
  }

  void _retry(SatLesson lesson) {
    final optionOrder = _shuffleOptions(lesson);
    setState(() {
      _index = 0;
      _selectedOptionId = null;
      _checked = false;
      _answeredCorrectly = false;
      _hintRevealed = false;
      _score = 0;
      _finished = false;
      _resultsRecorded = false;
      _xpAwarded = false;
      _optionOrder = optionOrder;
      _numericController.clear();
    });
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/sat');
    }
  }

  // Captured directly rather than looked up again in dispose(): by the
  // time dispose() runs, this ConsumerState's ref has already been torn
  // down and throws on read/watch, but the StateController itself is still
  // valid to call.
  late final StateController<bool> _lessonOpenNotifier;

  @override
  void initState() {
    super.initState();
    _lessonOpenNotifier = ref.read(satLessonOpenProvider.notifier);
    Future.microtask(() {
      if (mounted) _lessonOpenNotifier.state = true;
    });
  }

  @override
  void dispose() {
    // Riverpod forbids modifying a provider synchronously from dispose()
    // (it can run while the widget tree is locked for unmounting);
    // deferring to a microtask, same fix the framework itself suggests,
    // clears the flag right after this frame finishes instead. By the time
    // that microtask runs the whole provider container may itself have
    // been torn down (e.g. the app closed, or a test's ProviderScope was
    // disposed), so the notifier's own `mounted` flag is checked first.
    Future.microtask(() {
      if (_lessonOpenNotifier.mounted) _lessonOpenNotifier.state = false;
    });
    _numericController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lessonAsync = ref.watch(
      satLessonProvider((unitId: widget.unitId, lessonId: widget.lessonId)),
    );

    // Top-aligned for the intro and question screens: both live inside a
    // SingleChildScrollView, which under the loose constraints a Center
    // gives it sizes to its own content rather than filling the screen,
    // so centering it here would re-centre (and visibly jump) every time
    // the feedback panel changes the content's height. The results
    // screen has no such growing content, so it stays centred.
    final topAlign = lessonAsync.hasValue && !_finished;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(lessonAsync.valueOrNull?.title),
      body: SafeArea(
        child: Align(
          alignment: topAlign ? Alignment.topCenter : Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: lessonAsync.when(
              data: (lesson) => _finished
                  ? _buildResults(lesson)
                  : (_started ? _buildQuestion(lesson) : _buildIntro(lesson)),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'This lesson could not be loaded. Please try again later.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(String? title) {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22),
        onPressed: _close,
      ),
      title: Text(
        title ?? 'SAT Center',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildIntro(SatLesson lesson) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lesson.title,
            style: AppFonts.serif(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: SelectionArea(
              child: GptMarkdown(
                lesson.intro,
                useDollarSignsForLatex: true,
                html: false,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),
          ),
          if (lesson.figure != null) ...[
            const SizedBox(height: 20),
            SatFigureView(figure: lesson.figure!),
          ],
          if (lesson.explorer != null) ...[
            const SizedBox(height: 20),
            SatExplorerView(explorer: lesson.explorer!),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ClickableCursor(
              child: GestureDetector(
                onTap: () {
                  final optionOrder = _shuffleOptions(lesson);
                  setState(() {
                    _started = true;
                    _optionOrder = optionOrder;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Start',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(SatLesson lesson) {
    final question = lesson.questions[_index];
    final canCheck = question.isNumeric
        ? _numericController.text.trim().isNotEmpty
        : _selectedOptionId != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SegmentedProgressBar(
            current: _index,
            total: lesson.questions.length,
          ),
          const SizedBox(height: 20),
          SelectionArea(
            child: GptMarkdown(
              question.prompt,
              useDollarSignsForLatex: true,
              html: false,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          if (question.figure != null) ...[
            const SizedBox(height: 16),
            SatFigureView(figure: question.figure!),
          ],
          const SizedBox(height: 16),
          if (question.isNumeric)
            _NumericAnswerBox(
              controller: _numericController,
              enabled: !_checked,
              onChanged: () => setState(() {}),
              onSubmitted: () => _check(question),
            )
          else
            for (var i = 0; i < _optionOrder![_index].length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SatOptionCard(
                  letter: String.fromCharCode(
                    'A'.codeUnitAt(0) + i,
                  ),
                  option: _optionOrder![_index][i],
                  state: _optionVisualState(
                    question,
                    _optionOrder![_index][i].id,
                  ),
                  onTap: () => _selectOption(_optionOrder![_index][i].id),
                ),
              ),
          const SizedBox(height: 4),
          if (!_checked) ...[
            Row(
              children: [
                if (!_hintRevealed)
                  TextButton.icon(
                    onPressed: () => setState(() => _hintRevealed = true),
                    icon: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: AppColors.amber,
                    ),
                    label: Text(
                      'Hint',
                      style: TextStyle(
                        color: AppColors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const Spacer(),
                _PrimaryButton(
                  label: 'Check',
                  enabled: canCheck,
                  onTap: () => _check(question),
                ),
              ],
            ),
            if (_hintRevealed) ...[
              const SizedBox(height: 12),
              _HintPanel(hint: question.hint),
            ],
          ] else ...[
            if (_hintRevealed) ...[
              _HintPanel(hint: question.hint),
              const SizedBox(height: 12),
            ],
            _SatFeedbackPanel(
              correct: _answeredCorrectly,
              explanation: question.explanation,
            ),
            if (question.explorer != null) ...[
              const SizedBox(height: 16),
              SatExplorerView(explorer: question.explorer!),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: _PrimaryButton(
                label: 'Continue',
                enabled: true,
                onTap: () => _continue(lesson),
              ),
            ),
          ],
        ],
      ),
    );
  }

  _OptionVisualState _optionVisualState(SatQuestion question, String optionId) {
    if (!_checked) {
      return optionId == _selectedOptionId
          ? _OptionVisualState.selected
          : _OptionVisualState.neutral;
    }
    if (optionId == question.correctOptionId) return _OptionVisualState.correct;
    if (optionId == _selectedOptionId) return _OptionVisualState.incorrect;
    return _OptionVisualState.dimmed;
  }

  String _encouragingLine(int score, int total) {
    final pct = total == 0 ? 0.0 : score / total;
    if (pct == 1) return 'Perfect score. You have this topic locked in.';
    if (pct >= 0.8) return 'Strong work. You are close to mastering this.';
    if (pct >= 0.5) return 'Good progress. A bit more practice will help.';
    return 'A good starting point. Try this lesson again soon.';
  }

  Widget _buildResults(SatLesson lesson) {
    final total = lesson.questions.length;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_score / $total',
              style: AppFonts.serif(fontSize: 40, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Lesson complete',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            if (_xpAwarded) ...[
              const SizedBox(height: 6),
              Text(
                '+${Gamification.xpPerLesson} XP earned',
                style: TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              _encouragingLine(_score, total),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: () => _retry(lesson),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Retry lesson',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: _close,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Back to SAT Center',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              satTrademarkNotice,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 10.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Segmented progress bar ─────────────────────────────────────────────────

class _SegmentedProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const _SegmentedProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${current + 1} of $total',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Container(
                    height: 6,
                    color: i <= current ? AppColors.primary : AppColors.border,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ─── Numeric answer box ─────────────────────────────────────────────────────

class _NumericAnswerBox extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _NumericAnswerBox({
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted(),
      textInputAction: TextInputAction.done,
      // A standard numeric keypad (TextInputType.numberWithOptions) has no
      // "/" key on most platforms, and a typed answer can be a fraction
      // like "3/5". The full keyboard guarantees both "-" and "/" are
      // reachable; inputFormatters still restricts what can actually be
      // typed to the characters a numeric answer can use.
      keyboardType: TextInputType.text,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9./\-\s]'))],
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: 'Type your answer, e.g. 3/5 or -1.5',
        hintStyle: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

// ─── Option card ────────────────────────────────────────────────────────────

class _SatOptionCard extends StatelessWidget {
  final String letter;
  final SatOption option;
  final _OptionVisualState state;
  final VoidCallback onTap;

  const _SatOptionCard({
    required this.letter,
    required this.option,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.border;
    double borderWidth = 1.5;
    Color bgColor = AppColors.surfaceElevated;
    Color textColor = AppColors.textPrimary;
    Color badgeColor = AppColors.textMuted;
    Widget? trailing;
    double opacity = 1;

    switch (state) {
      case _OptionVisualState.neutral:
        break;
      case _OptionVisualState.selected:
        borderColor = AppColors.primary;
        borderWidth = 2.5;
        bgColor = AppColors.primary.withAlpha(20);
        badgeColor = AppColors.primary;
        break;
      case _OptionVisualState.correct:
        borderColor = AppColors.emerald;
        bgColor = AppColors.emerald.withAlpha(20);
        textColor = AppColors.emerald;
        badgeColor = AppColors.emerald;
        trailing = Icon(
          Icons.check_circle_rounded,
          color: AppColors.emerald,
          size: 18,
        );
        break;
      case _OptionVisualState.incorrect:
        borderColor = AppColors.rose;
        bgColor = AppColors.rose.withAlpha(20);
        textColor = AppColors.rose;
        badgeColor = AppColors.rose;
        trailing = Icon(Icons.cancel_rounded, color: AppColors.rose, size: 18);
        break;
      case _OptionVisualState.dimmed:
        opacity = 0.5;
        break;
    }

    return Opacity(
      opacity: opacity,
      child: ClickableCursor(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badgeColor.withAlpha(30),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GptMarkdown(
                    option.text,
                    useDollarSignsForLatex: true,
                    html: false,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Hint panel ─────────────────────────────────────────────────────────────

class _HintPanel extends StatelessWidget {
  final String hint;

  const _HintPanel({required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.amber.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.amber.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: AppColors.amber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: SelectionArea(
              child: GptMarkdown(
                hint,
                useDollarSignsForLatex: true,
                html: false,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Feedback panel ─────────────────────────────────────────────────────────

class _SatFeedbackPanel extends StatelessWidget {
  final bool correct;
  final String explanation;

  const _SatFeedbackPanel({required this.correct, required this.explanation});

  @override
  Widget build(BuildContext context) {
    final accent = correct ? AppColors.emerald : AppColors.rose;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withAlpha(16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_rounded : Icons.info_rounded,
                color: accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct' : 'Not quite',
                style: TextStyle(
                  color: accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectionArea(
            child: GptMarkdown(
              explanation,
              useDollarSignsForLatex: true,
              html: false,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Primary button ─────────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: ClickableCursor(
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
