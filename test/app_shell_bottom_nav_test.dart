import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:milestone_os/views/shell/app_shell.dart';

// Pumping the real AppShell would also build all six real shell screens
// (Dashboard, Strategy Hub, Matchmaker, Scholarships, Coach, Syndicates)
// into its IndexedStack at once, since AppShell hardcodes that list rather
// than taking it from the route tree. That drags in ~25 Firestore
// providers to stub plus pre-existing, unrelated layout issues in those
// screens that only show up once actually laid out. NarrowBottomBar and
// isMoreRoute are exported (no leading underscore) from app_shell.dart
// specifically so this test can exercise the real navigation/sheet code
// without any of that: it never touches a provider.
class _Blank extends StatelessWidget {
  const _Blank();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// Stand-ins for the three routes pushed outside the shell (University
// Directory, Quizzes, Lessons): a minimal, recognizable Scaffold is enough
// to prove context.push landed on the right route.
class _PushedPlaceholder extends StatelessWidget {
  final String title;
  const _PushedPlaceholder(this.title);
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(title)), body: const SizedBox());
}

// A tiny host that renders NarrowBottomBar for the current route, in place
// of AppShell's real _NarrowShell (same bar widget, none of the heavy
// screens behind it).
class _TestShell extends StatelessWidget {
  const _TestShell();
  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      body: const SizedBox.shrink(),
      bottomNavigationBar: NarrowBottomBar(location: location),
    );
  }
}

GoRouter _buildRouter() => GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => const _TestShell(),
      routes: [
        GoRoute(path: '/dashboard', builder: (context, state) => const _Blank()),
        GoRoute(path: '/strategy', builder: (context, state) => const _Blank()),
        GoRoute(path: '/matchmaker', builder: (context, state) => const _Blank()),
        GoRoute(
          path: '/scholarships',
          builder: (context, state) => const _Blank(),
        ),
        GoRoute(path: '/coach', builder: (context, state) => const _Blank()),
        GoRoute(path: '/syndicates', builder: (context, state) => const _Blank()),
      ],
    ),
    GoRoute(
      path: '/universities',
      builder: (context, state) =>
          const _PushedPlaceholder('University Directory'),
    ),
    GoRoute(
      path: '/quizzes',
      builder: (context, state) => const _PushedPlaceholder('Quizzes'),
    ),
    GoRoute(
      path: '/lessons',
      builder: (context, state) => const _PushedPlaceholder('Lessons'),
    ),
  ],
);

Future<GoRouter> _pumpShell(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = _buildRouter();
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('isMoreRoute', () {
    test('true for every More-sheet destination', () {
      expect(isMoreRoute('/matchmaker'), isTrue);
      expect(isMoreRoute('/syndicates'), isTrue);
      expect(isMoreRoute('/universities'), isTrue);
      expect(isMoreRoute('/quizzes'), isTrue);
      expect(isMoreRoute('/lessons'), isTrue);
    });

    test('false for a direct bottom-bar destination', () {
      expect(isMoreRoute('/dashboard'), isFalse);
      expect(isMoreRoute('/strategy'), isFalse);
      expect(isMoreRoute('/coach'), isFalse);
      expect(isMoreRoute('/scholarships'), isFalse);
    });
  });

  group('NarrowBottomBar at 360px width', () {
    testWidgets('shows exactly five tabs: Profile, Strategy, Coach, '
        'Scholarships, More', (tester) async {
      await _pumpShell(tester, const Size(360, 800));

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Strategy Hub'), findsOneWidget);
      expect(find.text('Coach'), findsOneWidget);
      expect(find.text('Scholarships'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      // The old six-item bar's remaining two destinations are not tabs.
      expect(find.text('Matchmaker'), findsNothing);
      expect(find.text('Syndicates'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'tapping More shows a sheet with every remaining destination',
      (tester) async {
        await _pumpShell(tester, const Size(360, 800));

        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();

        expect(find.text('Matchmaker'), findsOneWidget);
        expect(find.text('Syndicates'), findsOneWidget);
        expect(find.text('University Directory'), findsOneWidget);
        expect(find.text('Quizzes'), findsOneWidget);
        expect(find.text('Lessons'), findsOneWidget);
      },
    );

    testWidgets('tapping a More row navigates and closes the sheet', (
      tester,
    ) async {
      await _pumpShell(tester, const Size(360, 800));

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('University Directory'));
      await tester.pumpAndSettle();

      // The sheet closed (its other rows are gone)...
      expect(find.text('Quizzes'), findsNothing);
      // ...and the pushed placeholder for the destination is showing.
      expect(
        find.widgetWithText(AppBar, 'University Directory'),
        findsOneWidget,
      );
    });

    testWidgets('More is selected when the route is a More destination', (
      tester,
    ) async {
      final router = await _pumpShell(tester, const Size(360, 800));

      router.go('/matchmaker');
      await tester.pumpAndSettle();

      final moreSemantics = tester
          .widgetList<Semantics>(
            find.ancestor(of: find.text('More'), matching: find.byType(Semantics)),
          )
          .firstWhere((s) => s.properties.label == 'More');
      expect(moreSemantics.properties.selected, isTrue);
    });
  });

  testWidgets('NarrowBottomBar has no overflow at 1024px width', (
    tester,
  ) async {
    await _pumpShell(tester, const Size(1024, 800));
    expect(tester.takeException(), isNull);
  });
}
