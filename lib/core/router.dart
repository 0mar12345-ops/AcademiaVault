import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/providers.dart';
import 'theme.dart';
import '../views/auth/auth_screen.dart';
import '../views/app_shield/app_shield_screen.dart';
import '../views/curriculum/curriculum_screen.dart';
import '../views/gci/gci_screen.dart';
import '../views/university_match/university_match_screen.dart';
import '../views/legal/legal_screen.dart';
import '../views/trust/trust_screen.dart';
import '../views/blog/blog_list_screen.dart';
import '../views/blog/blog_post_screen.dart';
import '../views/about/about_screen.dart';
import '../views/errors/not_found_screen.dart';
import '../views/faq/faq_screen.dart';
import '../views/status/status_screen.dart';
import '../views/university_directory/university_directory_screen.dart';
import '../views/lessons/lesson_list_screen.dart';
import '../views/lessons/lesson_screen.dart';
import '../views/lor/teacher_portal_screen.dart';
import '../views/onboarding/onboarding_screen.dart';
import '../views/peer_rescue/peer_rescue_detail_screen.dart';
import '../views/peer_rescue/peer_rescue_screen.dart';
import '../views/portfolio/portfolio_screen.dart';
import '../views/quizzes/quiz_list_screen.dart';
import '../views/quizzes/quiz_screen.dart';
import '../views/quizzes/study_battle_leaderboard_screen.dart';
import '../views/quizzes/study_battle_screen.dart';
import '../views/sat/sat_center_screen.dart';
import '../views/sat/sat_lesson_screen.dart';
import '../views/shell/app_shell.dart';

/// Exposes the app's Navigator to widgets mounted outside the routed tree
/// (e.g. CookieConsentBanner, added via MaterialApp.builder as a sibling of
/// the router rather than a descendant of it).
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Lets code anywhere in the tree (e.g. GamificationSync, which sits above
/// its own Scaffold) show a SnackBar without needing a Scaffold ancestor.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Static (non-parameterized) paths defined in [routes] below. Used by the
/// redirect guard to tell "not signed in yet" (send to /auth) apart from
/// "not a route at all" (fall through to the custom 404 page) — kept in
/// sync with the `routes` list.
const _kStaticRoutePaths = {
  '/', '/terms', '/privacy', '/about', '/trust', '/blog', '/universities',
  '/faq', '/status', '/auth', '/onboarding', '/shield', '/curriculum',
  '/university-match', '/gci', '/quizzes', '/peer-rescue', '/lessons',
  '/dashboard', '/strategy', '/matchmaker', '/scholarships', '/coach',
  '/syndicates', '/sat',
};

/// Parameterized route prefixes from [routes], matched with startsWith.
const _kParameterizedRoutePrefixes = [
  '/blog/', '/portfolio/', '/teacher-portal/',
  '/quizzes/', '/peer-rescue/', '/lessons/', '/sat/',
];

bool _isKnownRoute(String path) {
  if (_kStaticRoutePaths.contains(path)) return true;
  return _kParameterizedRoutePrefixes.any((p) => path.startsWith(p));
}

final routerProvider = Provider<GoRouter>((ref) {
  // ChangeNotifier that pings the router whenever auth state OR profile changes,
  // causing go_router to re-run redirect logic immediately.
  final notifier = _AuthChangeNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: notifier,
    errorBuilder: (context, state) => const NotFoundScreen(),
    redirect: (context, state) {
      final path = state.uri.path;

      // Public routes — bypass ALL auth/onboarding guards unconditionally.
      if (path.startsWith('/portfolio/') ||
          path.startsWith('/teacher-portal/')) {
        return null;
      }

      final authAsync = ref.read(authStateProvider);

      // While Firebase is resolving the cached session, don't redirect.
      if (authAsync.isLoading) return null;

      final signedIn = authAsync.valueOrNull != null;

      if (!signedIn) {
        // These routes are publicly accessible without auth. '/' is
        // deliberately NOT in this list: the public landing page now lives
        // at marketing-site/ (academiavault.com), so a signed-out visitor
        // hitting the app's own '/' falls through to the same `/auth`
        // redirect below rather than rendering the retired LandingScreen.
        if (path == '/auth' ||
            path == '/terms' ||
            path == '/privacy' ||
            path == '/about' ||
            path == '/trust' ||
            path == '/blog' ||
            path.startsWith('/blog/') ||
            path == '/universities' ||
            path == '/faq' ||
            path == '/status') {
          return null;
        }
        // A broken/unknown URL — let it fall through to the 404 page
        // rather than funneling it into sign-in. Only recognized (but
        // auth-gated) routes send the user to /auth.
        if (!_isKnownRoute(path)) return null;
        return '/auth';
      }

      // Signed in — determine whether onboarding is still needed.
      final profileAsync = ref.read(profileProvider);
      if (profileAsync.isLoading)
        return null; // wait for first Firestore snapshot

      final needsOnboarding = (profileAsync.valueOrNull?.name ?? '').isEmpty;

      if (needsOnboarding) {
        // Hold new users on /onboarding; allow legal and public pages through.
        if (path == '/onboarding' ||
            path == '/terms' ||
            path == '/privacy' ||
            path == '/about' ||
            path == '/trust' ||
            path == '/blog' ||
            path.startsWith('/blog/') ||
            path == '/universities' ||
            path == '/faq' ||
            path == '/status' ||
            path.startsWith('/portfolio/') ||
            path.startsWith('/teacher-portal/')) {
          return null;
        }
        // Same as above: unknown URLs fall through to the 404 page instead
        // of being forced into onboarding.
        if (!_isKnownRoute(path)) return null;
        return '/onboarding';
      } else {
        // Profile complete — skip landing/auth/onboarding.
        if (path == '/' || path == '/auth' || path == '/onboarding') {
          return '/dashboard';
        }
        return null;
      }
    },
    routes: [
      // ── Root ─────────────────────────────────────────────────────────────
      // The redirect above always sends '/' on to /auth, /onboarding, or
      // /dashboard once auth state resolves, so this never renders anything
      // but a brief loading placeholder — just enough to avoid a flash of
      // the 404 page during the initial auth-loading window (see the
      // `authAsync.isLoading` early-return above, which applies to every
      // path, '/' included). Deliberately not LandingScreen: that page is
      // retired in favor of marketing-site/ at academiavault.com.
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: _RootLoadingScreen()),
      ),

      // ── Legal & info (public) ────────────────────────────────────────────
      GoRoute(
        path: '/terms',
        pageBuilder: (context, state) =>
            const MaterialPage(child: TermsScreen()),
      ),
      GoRoute(
        path: '/privacy',
        pageBuilder: (context, state) =>
            const MaterialPage(child: PrivacyScreen()),
      ),
      GoRoute(
        path: '/about',
        pageBuilder: (context, state) =>
            const MaterialPage(child: AboutScreen()),
      ),
      GoRoute(
        path: '/trust',
        pageBuilder: (context, state) =>
            const MaterialPage(child: TrustScreen()),
      ),
      GoRoute(
        path: '/blog',
        pageBuilder: (context, state) =>
            const MaterialPage(child: BlogListScreen()),
      ),
      GoRoute(
        path: '/blog/:slug',
        pageBuilder: (context, state) => MaterialPage(
          child: BlogPostScreen(slug: state.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: '/universities',
        pageBuilder: (context, state) =>
            const MaterialPage(child: UniversityDirectoryScreen()),
      ),
      GoRoute(
        path: '/faq',
        pageBuilder: (context, state) => const MaterialPage(child: FaqScreen()),
      ),
      GoRoute(
        path: '/status',
        pageBuilder: (context, state) =>
            const MaterialPage(child: StatusScreen()),
      ),

      // ── Unauthenticated ──────────────────────────────────────────────────
      GoRoute(
        path: '/auth',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AuthScreen()),
      ),

      // ── First-time setup ─────────────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: OnboardingScreen()),
      ),

      // ── Full-screen detail views (no shell/bottom-nav) ────────────────────
      GoRoute(
        path: '/shield',
        pageBuilder: (context, state) =>
            const MaterialPage(child: AppShieldScreen()),
      ),
      GoRoute(
        path: '/curriculum',
        pageBuilder: (context, state) =>
            const MaterialPage(child: CurriculumScreen()),
      ),
      GoRoute(
        path: '/university-match',
        pageBuilder: (context, state) =>
            const MaterialPage(child: UniversityMatchScreen()),
      ),
      GoRoute(
        path: '/gci',
        pageBuilder: (context, state) => const MaterialPage(child: GciScreen()),
      ),
      GoRoute(
        path: '/quizzes',
        pageBuilder: (context, state) =>
            const MaterialPage(child: QuizListScreen()),
      ),
      GoRoute(
        path: '/quizzes/:id',
        pageBuilder: (context, state) => MaterialPage(
          child: QuizScreen(quizId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/quizzes/:id/battle',
        pageBuilder: (context, state) => MaterialPage(
          child: StudyBattleScreen(quizId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/quizzes/:id/leaderboard',
        pageBuilder: (context, state) => MaterialPage(
          child: StudyBattleLeaderboardScreen(
            quizId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: '/peer-rescue',
        pageBuilder: (context, state) =>
            const MaterialPage(child: PeerRescueScreen()),
      ),
      GoRoute(
        path: '/peer-rescue/:id',
        pageBuilder: (context, state) => MaterialPage(
          child: PeerRescueDetailScreen(requestId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/lessons',
        pageBuilder: (context, state) =>
            const MaterialPage(child: LessonListScreen()),
      ),
      GoRoute(
        path: '/lessons/:id',
        pageBuilder: (context, state) => MaterialPage(
          child: LessonScreen(lessonId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/sat',
        pageBuilder: (context, state) =>
            const MaterialPage(child: SatCenterScreen()),
      ),
      GoRoute(
        path: '/sat/:unitId/:lessonId',
        pageBuilder: (context, state) => MaterialPage(
          child: SatLessonScreen(
            unitId: state.pathParameters['unitId']!,
            lessonId: state.pathParameters['lessonId']!,
          ),
        ),
      ),

      // ── Public pages (no auth required) ──────────────────────────────────
      GoRoute(
        path: '/portfolio/:uid',
        pageBuilder: (context, state) => MaterialPage(
          child: PortfolioScreen(uid: state.pathParameters['uid']!),
        ),
      ),
      GoRoute(
        path: '/teacher-portal/:token',
        pageBuilder: (context, state) => MaterialPage(
          child: TeacherPortalScreen(token: state.pathParameters['token']!),
        ),
      ),

      // ── Authenticated (navigation shell) ─────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => const AppShell(),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/strategy',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/matchmaker',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/scholarships',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/coach',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/syndicates',
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
        ],
      ),
    ],
  );
});

/// Bridges Riverpod's auth + profile streams to go_router's [refreshListenable]
/// so the router re-evaluates redirects on sign-in/out and profile updates.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(authStateProvider, (prev, next) => notifyListeners());
    ref.listen(profileProvider, (prev, next) => notifyListeners());
  }
}

/// What briefly shows at '/' while auth state is still resolving, before the
/// redirect above sends the visitor on to /auth, /onboarding, or /dashboard.
class _RootLoadingScreen extends StatelessWidget {
  const _RootLoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: const Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}
