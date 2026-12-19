import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'providers/providers.dart';
import 'services/storage_service.dart';
import 'widgets/cookie_consent.dart';
import 'widgets/guided_tour.dart';
import 'widgets/mascot_companion.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  // Flutter web SDK bug: the browser can hand DOM focus to the Flutter view
  // before the very first frame finishes layout. When that happens,
  // WidgetsBinding.handleViewFocusChanged (binding.dart) dispatches
  // didChangeViewFocus, which asks the reading-order focus-traversal policy
  // to sort every FocusNode in the tree by on-screen position — and
  // FocusNode.rect (focus_manager.dart) reads RenderBox.size with no
  // hasSize guard. On this app's eagerly-built, section-heavy landing page
  // that race is effectively guaranteed to lose at least once, throwing
  // "RenderBox was not laid out" from deep inside the SDK's own observer
  // dispatch (already try/caught there — confirmed harmless to rendering
  // and interaction, verified via screenshot). No app code is on the stack.
  // Suppress only this exact, narrowly-matched signature; everything else
  // still goes through the normal error presenter.
  FlutterError.onError = (FlutterErrorDetails details) {
    final isKnownViewFocusRace =
        details.library == 'widgets library' &&
        details.context?.toString().contains('didChangeViewFocus') == true &&
        details.exceptionAsString().contains('RenderBox was not laid out');
    if (isKnownViewFocusRace) {
      debugPrint(
        '[main] Suppressed known Flutter SDK view-focus race '
        '(harmless, see main.dart comment): ${details.exceptionAsString()}',
      );
      return;
    }
    FlutterError.presentError(details);
  };

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Connect to Firebase and bootstrap local storage in parallel — neither
  // depends on the other, so there's no reason to serialize them.
  final firebaseInit = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final storageInit = StorageService.create();
  await firebaseInit;

  // Activate App Check to attest that requests to Firebase AI Logic and
  // Firestore come from this app, not a scripted client. Deliberately not
  // awaited: activation involves loading and running the reCAPTCHA v3
  // script, which is one of the slowest steps in boot and isn't needed
  // until the first outgoing Firebase request — which happens well after
  // first frame (post-routing/auth). Any request fired in that brief
  // window is simply unprotected rather than blocked; that's an accepted
  // tradeoff for not delaying first paint.
  unawaited(
    FirebaseAppCheck.instance.activate(
      webProvider: ReCaptchaV3Provider(
        '6Ldr6Y0tAAAAAAePdG1ESEnpdVto9JN5BuwTnnny',
      ),
    ),
  );

  final storage = await storageInit;

  // Landing-page theme handoff: app.academiavault.com can't read the
  // marketing site's own localStorage (different origin), so the
  // marketing site instead passes the visitor's chosen theme as
  // ?theme=light|dark on every link/redirect into the app. Read it here,
  // before runApp()/the router ever runs (so nothing can rewrite the URL
  // out from under it first), and persist it as this visit's stored theme
  // preference. ThemeModeNotifier's constructor (providers.dart) reads
  // storage synchronously as its initial state, so this wins the very
  // first frame. Caveat: for a signed-in visitor whose Firestore profile
  // has a different saved theme, profileProvider's listener
  // (fireImmediately: true) fires right after and calls
  // applyRemoteString, which will override this if the remote value
  // differs — the URL value is only guaranteed to win until that remote
  // preference arrives, not for the rest of the session.
  final urlTheme = Uri.base.queryParameters['theme'];
  if (urlTheme != null && (urlTheme == 'light' || urlTheme == 'dark')) {
    await storage.saveThemeMode(urlTheme);
  }

  runApp(
    ProviderScope(
      overrides: [
        // Inject the live StorageService instance into the Riverpod graph.
        storageServiceProvider.overrideWithValue(storage),
      ],
      child: const MilestoneOSApp(),
    ),
  );
}

class MilestoneOSApp extends ConsumerWidget {
  const MilestoneOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    ref.watch(memberIdClaimProvider);
    return MaterialApp.router(
      title: 'AcademiaVault',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) => Stack(
              children: [
                if (child != null) SelectionArea(child: child),
                const CookieConsentBanner(),
                const MascotCompanion(),
                const GuidedTourOverlay(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
