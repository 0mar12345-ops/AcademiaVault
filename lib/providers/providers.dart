import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../models/sat_models.dart';
import '../services/sat_content_service.dart';
import '../services/storage_service.dart';
import '../data/competitions_data.dart';
import '../data/scholarships_data.dart';
import '../services/ai_coach_service.dart';
import '../services/clipboard_paste_listener.dart';
import '../services/firestore_service.dart';
import '../services/lesson_progress_service.dart';
import '../services/problem_image_picker.dart';
import '../services/shield_service.dart';
import '../services/simulator_service.dart';
import '../services/university_match_service.dart';
import '../providers/auth_provider.dart';

// ─── Infrastructure ───────────────────────────────────────────────────────────

/// Overridden in main() before runApp.
final storageServiceProvider = Provider<StorageService>(
  (_) => throw StateError(
    'StorageService not initialised. Override in ProviderScope.',
  ),
);

final aiCoachServiceProvider = Provider<AiCoachService>(
  (_) => AiCoachService.instance,
);

/// A fresh [ProblemImagePicker] per read: it is a thin, stateless wrapper
/// (see its own doc comment), so there is nothing to gain from sharing one
/// instance, and a test can override this provider with a fake that
/// returns a canned [PreparedProblemImage] or throws a chosen
/// [ProblemImageException] without touching the real picker or platform.
final problemImagePickerProvider = Provider<ProblemImagePicker>(
  (_) => ProblemImagePicker(),
);

/// The registrar function for the Ctrl+V/Cmd+V screenshot paste listener
/// (see clipboard_paste_listener.dart): a provider, like
/// [problemImagePickerProvider] above, so a test can override it with a
/// fake that captures the canHandle/onImage callbacks instead of touching
/// the real browser paste event (which a VM test can't dispatch anyway,
/// since the real listener only exists on web).
typedef PasteImageListenerRegistrar =
    void Function() Function({
      required bool Function() canHandle,
      required void Function(Uint8List bytes) onImage,
    });

final pasteImageListenerProvider = Provider<PasteImageListenerRegistrar>(
  (_) => registerPasteImageListener,
);

final firestoreServiceProvider = Provider<FirestoreService>(
  (_) => FirestoreService.instance,
);

// ─── SAT Math Center ──────────────────────────────────────────────────────

/// A single [SatContentService] instance (it caches parsed content, so it
/// should stay alive for the app's lifetime rather than being recreated per
/// read). A test can override this with one built from a fake AssetBundle.
final satContentServiceProvider = Provider<SatContentService>(
  (_) => SatContentService(),
);

final satRoadmapProvider = FutureProvider<SatRoadmap>(
  (ref) => ref.watch(satContentServiceProvider).loadRoadmap(),
);

/// A lesson by (unitId, lessonId), for example
/// `ref.watch(satLessonProvider((unitId: 'algebra', lessonId: 'linear-equations-one-variable')))`.
final satLessonProvider =
    FutureProvider.family<SatLesson, ({String unitId, String lessonId})>(
      (ref, key) => ref
          .watch(satContentServiceProvider)
          .loadLesson(key.unitId, key.lessonId),
    );

final satProgressProvider = StreamProvider.autoDispose<List<SatProgress>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).satProgressStream(uid);
});

/// Wraps [FirestoreService.recordSatAttempt] as a provider, the same seam
/// pattern as [pasteImageListenerProvider] above: FirestoreService's
/// constructor is private (only one real instance exists), so a widget
/// test can't build a fake subtype of it directly. Overriding this
/// provider instead lets a test capture the call and its arguments, or
/// return a canned XP-awarded bool, without touching Firestore.
typedef SatAttemptRecorder =
    Future<bool> Function(
      String uid,
      String lessonId, {
      required int score,
      required int total,
    });

final satRecordAttemptProvider = Provider<SatAttemptRecorder>(
  (ref) => ref.watch(firestoreServiceProvider).recordSatAttempt,
);

/// True while the SAT lesson player is on screen. Set by [SatLessonScreen]'s
/// initState/dispose. Lesson routes are opened with context.push, so the
/// browser URL and the router's own location stay on the page beneath (for
/// example /dashboard) the whole time the lesson is on top; a path check
/// against the router's location can never see the lesson. This flag reads
/// the widget tree instead, so it reflects what is actually on screen.
final satLessonOpenProvider = StateProvider<bool>((ref) => false);

/// Supplies the [Random] source [SatLessonScreen] shuffles a question's
/// answer options with. One instance persists for the provider's lifetime,
/// so each shuffle (triggered on lesson start or retry) keeps advancing the
/// same sequence rather than resetting; a test overrides this with a seeded
/// Random for a deterministic, reproducible option order.
final satOptionShuffleRandomProvider = Provider<Random>((ref) => Random());

final coachSessionsProvider = StreamProvider.autoDispose<List<CoachSession>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).coachSessionsStream(uid);
});

/// Current signed-in UID, or null when signed out.
final currentUidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid;
});

// ─── User profile — used by router for onboarding gate ───────────────────────

/// Non-autoDispose so the router can always read it via ref.listen/ref.read.
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).profileStream(uid);
});

/// Lazily claims a public member ID for the signed-in user the first time
/// their profile loads with memberId still null. FirestoreService itself
/// guards against two concurrent claim attempts for the same uid, so this
/// provider can simply fire on every profile update without its own
/// deduplication logic.
final memberIdClaimProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<UserProfile?>>(
    profileProvider,
    (_, next) {
      final uid = ref.read(currentUidProvider);
      final profile = next.valueOrNull;
      if (uid == null || profile == null || profile.memberId != null) return;
      ref.read(firestoreServiceProvider).claimMemberIdIfNeeded(uid);
    },
    fireImmediately: true,
  );
});

// ─── Soft usage limits (free vs paid, stage 1: AI Coach only) ───────────────

/// config/limits, read live so a console edit takes effect without a release.
final limitsConfigProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  return ref.read(firestoreServiceProvider).limitsConfigStream();
});

/// entitlements/{uid}.plan, or null (free) when no entitlements doc exists.
final entitlementPlanProvider = StreamProvider.autoDispose<String?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).entitlementPlanStream(uid);
});

/// Whether the signed-in student is on the strategic plan, the same check
/// already used for gating Shield scans (see app_shield_screen.dart). A
/// plain Provider (not a StreamProvider) so it can be overridden with a
/// simple bool in a widget test, without wiring up the whole entitlements
/// stream.
final satIsStrategicPlanProvider = Provider<bool>((ref) {
  return ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
});

/// This calendar month's AI Coach session count.
final aiCoachUsageCountProvider = StreamProvider.autoDispose<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).usageCountStream(uid, 'aiCoach');
});

/// This calendar month's App Shield scan count.
final shieldUsageCountProvider = StreamProvider.autoDispose<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).usageCountStream(uid, 'shield');
});

/// This calendar month's Intelligence Report generation count.
final intelligenceReportUsageCountProvider = StreamProvider.autoDispose<int>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref
      .read(firestoreServiceProvider)
      .usageCountStream(uid, 'intelligenceReport');
});

/// This calendar month's Letter of Recommendation draft count.
final lorUsageCountProvider = StreamProvider.autoDispose<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).usageCountStream(uid, 'lor');
});

/// This calendar month's "I still don't get it" step re-explanation count.
final stepHelpUsageCountProvider = StreamProvider.autoDispose<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).usageCountStream(uid, 'stepHelp');
});

// ─── Firestore-backed academic data ──────────────────────────────────────────

final subjectsProvider = StreamProvider.autoDispose<List<Subject>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).subjectsStream(uid);
});

final achievementsProvider = StreamProvider.autoDispose<List<Achievement>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).achievementsStream(uid);
});

final leadershipProvider = StreamProvider.autoDispose<List<LeadershipRole>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).leadershipStream(uid);
});

// ─── Competitions — sourced from curated kCompetitions list ──────────────────

final competitionsProvider = Provider<List<Competition>>((ref) {
  Competition toCompetition(CompetitionEntry e) {
    final cat = switch (e.categoryKey) {
      'math' => CompetitionCategory.math,
      'physics' => CompetitionCategory.physics,
      'essay' => CompetitionCategory.essay,
      'science' => CompetitionCategory.science,
      'computerScience' => CompetitionCategory.cs,
      'business' => CompetitionCategory.business,
      _ => CompetitionCategory.general,
    };
    final status = switch (e) {
      _ when e.isPast => CompetitionStatus.completed,
      _ when e.isClosing => CompetitionStatus.closingSoon,
      _ when e.daysUntil <= 90 => CompetitionStatus.open,
      _ => CompetitionStatus.upcoming,
    };
    return Competition(
      name: e.name,
      organizer: e.organizer,
      description: e.description,
      category: cat,
      categoryKey: e.categoryKey,
      status: status,
      registrationDeadline: e.deadline,
      competitionDate: e.deadline,
      prize: null,
      difficulty: '',
      url: e.url,
    );
  }

  return (List<CompetitionEntry>.from(kCompetitions)
        ..sort((a, b) => a.deadline.compareTo(b.deadline)))
      .map(toCompetition)
      .toList();
});

// ─── My Competitions — Firestore-backed ──────────────────────────────────────

final myCompetitionsProvider = StreamProvider.autoDispose<List<MyCompetition>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).myCompetitionsStream(uid);
});

// ─── University Applications — Firestore-backed ───────────────────────────────

final universityApplicationsProvider =
    StreamProvider.autoDispose<List<UniversityApplication>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref
          .read(firestoreServiceProvider)
          .universityApplicationsStream(uid);
    });

// ─── Scholarships — static curated list ─────────────────────────────────────

final scholarshipsProvider = Provider<List<ScholarshipEntry>>((ref) {
  return List<ScholarshipEntry>.from(kScholarships)
    ..sort((a, b) => a.deadline.compareTo(b.deadline));
});

// ─── My Scholarships — Firestore-backed ──────────────────────────────────────

final myScholarshipsProvider = StreamProvider.autoDispose<List<MyScholarship>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).myScholarshipsStream(uid);
});

final savedScholarshipNamesProvider = Provider.autoDispose<Set<String>>((ref) {
  return ref
          .watch(myScholarshipsProvider)
          .valueOrNull
          ?.map((s) => s.name)
          .toSet() ??
      {};
});

// ─── Portfolio Views — Firestore-backed ──────────────────────────────────────

final portfolioViewsProvider = StreamProvider.autoDispose<List<PortfolioView>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).portfolioViewsStream(uid);
});

/// Set of registered competition names — derived from Firestore so the
/// Matchmaker can read it with ref.watch(registeredCompetitionsProvider)
/// and get a plain `Set<String>` (same type as before, no AsyncValue).
final registeredCompetitionsProvider = Provider.autoDispose<Set<String>>((ref) {
  return ref
          .watch(myCompetitionsProvider)
          .valueOrNull
          ?.map((c) => c.name)
          .toSet() ??
      {};
});

// ─── Chat — persisted to SharedPreferences ────────────────────────────────────

final chatMessagesProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
      final storage = ref.watch(storageServiceProvider);
      return ChatNotifier(storage);
    });

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final StorageService _storage;

  ChatNotifier(this._storage) : super([]) {
    _load();
  }

  void _load() {
    final saved = _storage.loadChatMessages();
    state = saved.isEmpty ? _seed : saved;
  }

  void addMessage(ChatMessage message) {
    state = [...state, message];
    _storage.saveChatMessages(state);
  }

  void clearHistory() {
    state = _seed;
    _storage.saveChatMessages(state);
  }

  static final _seed = [
    ChatMessage(
      id: '1',
      content:
          "Welcome to your **Reasoning Coach**. I can help you:\n\n"
          "• Break down Olympiad-level logic and math puzzles\n"
          "• Give rubric-based feedback on John Locke or IB essays\n"
          "• Explain physics derivations step-by-step\n"
          "• Drill competition problem patterns\n\n"
          "What would you like to work on today?",
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      type: MessageType.text,
    ),
  ];
}

// ─── LOR Tokens ───────────────────────────────────────────────────────────────

final lorTokensProvider = StreamProvider.autoDispose<List<LorToken>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).lorTokensForUserStream(uid);
});

// ─── GCI Leaderboard ──────────────────────────────────────────────────────────

final gciLeaderboardProvider =
    StreamProvider.autoDispose<List<GciLeaderboardEntry>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref.read(firestoreServiceProvider).gciLeaderboardStream();
    });

// ─── Study Battle Leaderboards ─────────────────────────────────────────────────
// Scoped per quiz topic (unlike the single global GCI leaderboard), so these
// are `.family` providers keyed by quizId.

final studyBattleAllTimeLeaderboardProvider = StreamProvider.autoDispose
    .family<List<StudyBattleResult>, String>((ref, quizId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref
          .read(firestoreServiceProvider)
          .studyBattleAllTimeLeaderboardStream(quizId);
    });

final studyBattleWeeklyLeaderboardProvider = StreamProvider.autoDispose
    .family<List<StudyBattleResult>, String>((ref, quizId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref
          .read(firestoreServiceProvider)
          .studyBattleWeeklyLeaderboardStream(quizId);
    });

// ─── Intelligence Report ──────────────────────────────────────────────────────

final intelligenceReportProvider =
    StreamProvider.autoDispose<IntelligenceReport?>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref.read(firestoreServiceProvider).intelligenceReportStream(uid);
    });

// ─── Profile Simulator ────────────────────────────────────────────────────────

final simulatorServiceProvider = Provider<SimulatorService>(
  (_) => SimulatorService.instance,
);

final simulatorGoalsProvider = StreamProvider.autoDispose<List<SimulatorGoal>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).simulatorGoalsStream(uid);
});

// ─── University Match ─────────────────────────────────────────────────────────

final universityMatchServiceProvider = Provider<UniversityMatchService>(
  (_) => UniversityMatchService.instance,
);

final universityMatchProvider =
    StreamProvider.autoDispose<UniversityMatchReport?>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref.read(firestoreServiceProvider).universityMatchStream(uid);
    });

// ─── Shield ───────────────────────────────────────────────────────────────────

final shieldServiceProvider = Provider<ShieldService>(
  (_) => ShieldService.instance,
);

final shieldAnalysesProvider = StreamProvider.autoDispose<List<ShieldAnalysis>>(
  (ref) {
    final uid = ref.watch(currentUidProvider);
    if (uid == null) return const Stream.empty();
    return ref.read(firestoreServiceProvider).shieldAnalysesStream(uid);
  },
);

// ─── Cookie Consent — local-first, synced to Firestore when signed in ────────

/// `null` state means "undecided" — the banner shows until a choice is made.
final cookieConsentProvider =
    StateNotifierProvider<CookieConsentNotifier, CookieConsent?>((ref) {
      final notifier = CookieConsentNotifier(
        ref.watch(storageServiceProvider),
        ref.read(firestoreServiceProvider),
      );
      ref.listen<String?>(
        currentUidProvider,
        (_, uid) => notifier.onUidChanged(uid),
        fireImmediately: true,
      );
      return notifier;
    });

class CookieConsentNotifier extends StateNotifier<CookieConsent?> {
  final StorageService _storage;
  final FirestoreService _firestore;
  StreamSubscription<CookieConsent?>? _sub;

  CookieConsentNotifier(this._storage, this._firestore) : super(null) {
    state = _storage.loadCookieConsent();
  }

  void onUidChanged(String? uid) {
    _sub?.cancel();
    _sub = null;
    if (uid == null) return;
    _sub = _firestore.cookieConsentStream(uid).listen((remote) {
      if (remote != null) {
        state = remote;
        _storage.saveCookieConsent(remote);
      } else if (state != null) {
        _firestore.saveCookieConsent(uid, state!);
      }
    });
  }

  Future<void> setConsent(CookieConsent consent, {String? uid}) async {
    state = consent;
    await _storage.saveCookieConsent(consent);
    if (uid != null) {
      await _firestore.saveCookieConsent(uid, consent);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ─── Theme Mode — local-first, synced to Firestore when signed in ────────────

/// Defaults to dark until a stored preference (local or remote) says
/// otherwise. Local storage applies instantly on launch; once signed in,
/// the Firestore profile (via [profileProvider], same field it's written
/// through — see [FirestoreService.setThemeMode]) becomes the source of
/// truth and is mirrored back into local storage.
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  final notifier = ThemeModeNotifier(
    ref.watch(storageServiceProvider),
    ref.read(firestoreServiceProvider),
  );
  ref.listen<AsyncValue<UserProfile?>>(profileProvider, (_, next) {
    final remote = next.valueOrNull?.themeMode;
    if (remote != null) notifier.applyRemoteString(remote);
  }, fireImmediately: true);
  return notifier;
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final StorageService _storage;
  final FirestoreService _firestore;

  ThemeModeNotifier(this._storage, this._firestore) : super(ThemeMode.dark) {
    final local = _storage.loadThemeMode();
    if (local != null) _apply(mode: _parse(local));
  }

  static ThemeMode _parse(String mode) => switch (mode) {
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => ThemeMode.dark,
  };

  /// Theme mode arriving from the Firestore profile stream.
  void applyRemoteString(String mode) {
    if (_parse(mode) == state) return;
    _apply(mode: _parse(mode));
    _storage.saveThemeMode(mode);
    // AppColors reads are plain static getters, not InheritedWidget-backed,
    // so widgets outside the small set that already watch themeModeProvider
    // won't otherwise notice the new colors. reassembleApplication() forces
    // every currently-mounted widget to re-run build() in place — the same
    // mechanism hot reload uses — without unmounting anything, so open
    // routes/modal sheets survive.
    WidgetsBinding.instance.reassembleApplication();
  }

  /// User-initiated change from onboarding or Settings.
  Future<void> setMode(ThemeMode mode, {String? uid}) async {
    _apply(mode: mode);
    await _storage.saveThemeMode(mode.name);
    if (uid != null) {
      await _firestore.setThemeMode(uid, mode.name);
    }
    await WidgetsBinding.instance.reassembleApplication();
  }

  void _apply({required ThemeMode mode}) {
    state = mode;
    AppColors.setBrightness(_resolveBrightness(mode));
  }

  Brightness _resolveBrightness(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
  };
}

// ─── Syndicates — Firestore-backed ───────────────────────────────────────────

final syndicatesProvider = StreamProvider.autoDispose<List<Syndicate>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreServiceProvider).syndicatesStream();
});

// ─── Peer Rescue — Firestore-backed ──────────────────────────────────────────

final peerRescueOpenRequestsProvider =
    StreamProvider.autoDispose<List<PeerRescueRequest>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref.read(firestoreServiceProvider).peerRescueOpenRequestsStream();
    });

final peerRescueRequestProvider = StreamProvider.autoDispose
    .family<PeerRescueRequest?, String>((ref, requestId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref
          .read(firestoreServiceProvider)
          .peerRescueRequestStream(requestId);
    });

final peerRescueRepliesProvider = StreamProvider.autoDispose
    .family<List<PeerRescueReply>, String>((ref, requestId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return const Stream.empty();
      return ref
          .read(firestoreServiceProvider)
          .peerRescueRepliesStream(requestId);
    });

/// Whether the signed-in user is the author of [requestId]. The public
/// request document no longer carries a uid to compare against directly, so
/// this reads the private `users/{uid}/peerRescuePosts/{requestId}` marker
/// written alongside the request at creation time — a UX affordance only,
/// not the security check (that lives in the Firestore rules' get() against
/// peer_rescue_identity_map).
final peerRescueIsMyRequestProvider = StreamProvider.autoDispose
    .family<bool, String>((ref, requestId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(false);
      return ref
          .read(firestoreServiceProvider)
          .isMyPeerRescueRequestStream(uid, requestId);
    });

// ─── Lessons — on-device progress ────────────────────────────────────────────

/// (steps completed, whether the lesson has been finished) for a given
/// lesson id, read from [LessonProgressService].
final lessonProgressProvider = FutureProvider.autoDispose
    .family<({int stepsCompleted, bool completed}), String>((
      ref,
      lessonId,
    ) async {
      final steps = await LessonProgressService.stepsCompleted(lessonId);
      final completed = await LessonProgressService.isCompleted(lessonId);
      return (stepsCompleted: steps, completed: completed);
    });
