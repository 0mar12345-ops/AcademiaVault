import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router.dart';
import '../core/theme.dart';
import '../providers/providers.dart';
import '../views/dashboard/dashboard_screen.dart' show openSettingsSheet;
import '../views/shell/app_shell.dart' show narrowBottomBarHeight;
import 'glass_card.dart';
import 'guided_tour.dart';

// Shell routes that render the narrow bottom bar (app_shell.dart's
// _BottomBar) and are not already excluded above by the "/coach" check.
// On narrow screens the mascot would otherwise sit on bottom:20, right on
// top of the bar's tabs.
const _narrowBottomBarRoutes = [
  '/dashboard',
  '/strategy',
  '/matchmaker',
  '/scholarships',
  '/syndicates',
];

/// Visual treatment for a [MascotAction] button.
enum MascotActionStyle { primary, outline, text }

/// A single action button rendered inside the mascot's speech bubble.
class MascotAction {
  final String label;
  final VoidCallback onTap;
  final MascotActionStyle style;

  const MascotAction({
    required this.label,
    required this.onTap,
    this.style = MascotActionStyle.outline,
  });
}

/// A single tappable row rendered inside the mascot's idle "quick help" menu.
class MascotHelpOption {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const MascotHelpOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

/// Message/visibility state for the floating [MascotCompanion].
class MascotMessageState {
  final String? message;
  final bool visible;
  final List<MascotAction>? actions;
  // True while the guided tour is presenting its own mascot instance next
  // to each highlighted target — the floating companion hides entirely so
  // two mascots never appear on screen at once.
  final bool paused;

  const MascotMessageState({
    this.message,
    this.visible = false,
    this.actions,
    this.paused = false,
  });

  MascotMessageState copyWith({
    String? message,
    bool? visible,
    List<MascotAction>? actions,
    bool? paused,
    bool clearActions = false,
  }) => MascotMessageState(
    message: message ?? this.message,
    visible: visible ?? this.visible,
    actions: clearActions ? null : (actions ?? this.actions),
    paused: paused ?? this.paused,
  );
}

/// Simple controller API for the mascot's speech bubble:
/// `showMessage(text, autoHide: ...)` / `hide()`.
class MascotController extends StateNotifier<MascotMessageState> {
  MascotController(this._ref) : super(const MascotMessageState()) {
    // TEMP DEBUG (Part 2 sound investigation): the play() Future only
    // rejects when the browser refuses the call outright (autoplay policy).
    // Errors from a bad/undecodable source surface asynchronously on this
    // log stream instead, so we listen here to make those visible too.
    _logSub = _player.onLog.listen(
      (log) => debugPrint('[MascotChime] audioplayers log: $log'),
      onError: (Object e) =>
          debugPrint('[MascotChime] audioplayers stream error: $e'),
    );
  }

  final Ref _ref;
  Timer? _hideTimer;
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription _logSub;

  void showMessage(
    String text, {
    Duration? autoHide,
    List<MascotAction>? actions,
  }) {
    _hideTimer?.cancel();
    state = state.copyWith(
      message: text,
      visible: true,
      actions: actions,
      clearActions: actions == null,
    );
    if (autoHide != null) {
      _hideTimer = Timer(autoHide, hide);
    }
    _playChime();
  }

  void hide() {
    _hideTimer?.cancel();
    state = state.copyWith(visible: false);
  }

  void pause() {
    _hideTimer?.cancel();
    state = state.copyWith(visible: false, paused: true);
  }

  void resume() => state = state.copyWith(paused: false);

  // A short local "pop" plays whenever the speech bubble appears, unless the
  // user has turned the mascot off. Browsers block audio before the page
  // has received a user gesture, so a rejection here is expected for the
  // very first auto-fired greeting — not a bug. TEMP DEBUG: logging
  // success/failure so that's actually visible instead of silently assumed.
  void _playChime() {
    final showMascot =
        _ref.read(profileProvider).valueOrNull?.showMascot ?? true;
    if (!showMascot) return;
    unawaited(
      _player
          .play(AssetSource('sounds/pop.wav'), volume: 0.5)
          .then((_) => debugPrint('[MascotChime] play() resolved OK'))
          .catchError(
            (Object e) => debugPrint('[MascotChime] play() rejected: $e'),
          ),
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _logSub.cancel();
    _player.dispose();
    super.dispose();
  }
}

final mascotControllerProvider =
    StateNotifierProvider<MascotController, MascotMessageState>(
      (ref) => MascotController(ref),
    );

/// Floating mascot ("Vault") pinned to the bottom-right corner. Tapping it
/// toggles the speech bubble. Hidden entirely when the user has turned the
/// assistant off in Settings, or while a guided tour is active.
class MascotCompanion extends ConsumerStatefulWidget {
  const MascotCompanion({super.key});

  @override
  ConsumerState<MascotCompanion> createState() => _MascotCompanionState();
}

class _MascotCompanionState extends ConsumerState<MascotCompanion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;
  bool _helpMenuOpen = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  MascotHelpOption get _sayHiOption => MascotHelpOption(
    icon: Icons.waving_hand_rounded,
    label: 'Just say hi',
    onTap: () {
      setState(() => _helpMenuOpen = false);
      ref
          .read(mascotControllerProvider.notifier)
          .showMessage(
            'Hi! Good to see you. Let me know if you need anything.',
            autoHide: const Duration(seconds: 4),
          );
    },
  );

  /// Menu shown inside the signed-in app, where the guided tour and
  /// authenticated routes (Matchmaker, Settings, the Vault) are reachable.
  List<MascotHelpOption> _buildSignedInHelpOptions(MascotController notifier) {
    return [
      MascotHelpOption(
        icon: Icons.replay_rounded,
        label: 'Restart the guided tour',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          ref
              .read(guidedTourControllerProvider.notifier)
              .start(defaultTourSteps);
        },
      ),
      MascotHelpOption(
        icon: Icons.emoji_events_outlined,
        label: 'Where do I track competitions?',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          notifier.showMessage(
            "Head to Matchmaker — that's where you browse and register "
            'for competitions.',
            actions: [
              MascotAction(
                label: 'Go to Matchmaker',
                style: MascotActionStyle.primary,
                onTap: () {
                  notifier.hide();
                  context.go('/matchmaker');
                },
              ),
            ],
          );
        },
      ),
      MascotHelpOption(
        icon: Icons.school_outlined,
        label: 'How do I change my target university?',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          notifier.showMessage(
            'You can set that in Settings — tap below to open it.',
            actions: [
              MascotAction(
                label: 'Open Settings',
                style: MascotActionStyle.primary,
                onTap: () {
                  notifier.hide();
                  openSettingsSheet(context);
                },
              ),
            ],
          );
        },
      ),
      MascotHelpOption(
        icon: Icons.explore_outlined,
        label: "I'm lost, take me to my Vault",
        onTap: () {
          setState(() => _helpMenuOpen = false);
          context.go('/dashboard');
        },
      ),
      _sayHiOption,
    ];
  }

  /// Menu shown on public routes (landing page, blog, university directory,
  /// etc.) to a signed-out visitor — no guided tour and no authenticated
  /// routes, since both would either no-op or bounce them to /auth.
  List<MascotHelpOption> _buildSignedOutHelpOptions(MascotController notifier) {
    return [
      MascotHelpOption(
        icon: Icons.auto_awesome_outlined,
        label: 'What can AcademiaVault do?',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          notifier.showMessage(
            'AcademiaVault helps you track competitions, achievements, and '
            'leadership in one Vault, then matches you with opportunities '
            "and scholarships that fit your goals. Scroll down to see it "
            'in action!',
            autoHide: const Duration(seconds: 6),
          );
        },
      ),
      MascotHelpOption(
        icon: Icons.savings_outlined,
        label: 'Is it free?',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          notifier.showMessage(
            'Yep! Core features are free forever. There\'s an optional '
            'paid tier for deeper AI coaching.',
            autoHide: const Duration(seconds: 5),
          );
        },
      ),
      MascotHelpOption(
        icon: Icons.rocket_launch_outlined,
        label: 'How do I get started?',
        onTap: () {
          setState(() => _helpMenuOpen = false);
          context.go('/auth');
        },
      ),
      _sayHiOption,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final showMascot = profile?.showMascot ?? true;
    final mascotState = ref.watch(mascotControllerProvider);
    final isSignedIn = ref.watch(currentUidProvider) != null;

    if (!showMascot || mascotState.paused) return const SizedBox.shrink();

    // The SAT lesson player is opened with context.push, so the router's own
    // location stays on the page beneath (e.g. /dashboard) for as long as
    // the lesson is on top; a path check against the router can never see
    // it. satLessonOpenProvider is set directly by the lesson screen's
    // initState/dispose instead, so it reflects what is actually on screen,
    // on both desktop and phone widths.
    final satLessonOpen = ref.watch(satLessonOpenProvider);
    if (satLessonOpen) return const SizedBox.shrink();

    // This widget is mounted as a sibling of the routed content (see
    // main.dart's Overlay), not a descendant of it, so GoRouterState.of
    // isn't available here — the router's own routeInformationProvider is
    // listened to directly instead.
    final router = ref.watch(routerProvider);
    return ListenableBuilder(
      listenable: router.routeInformationProvider,
      builder: (context, _) {
        final path = router.routeInformationProvider.value.uri.path;
        // Hidden on the Coach screen: its floating position covers "Show
        // all steps" and the Quick check tiles there.
        if (path.startsWith('/coach')) {
          return const SizedBox.shrink();
        }
        return _buildMascot(context, isSignedIn, mascotState, path);
      },
    );
  }

  Widget _buildMascot(
    BuildContext context,
    bool isSignedIn,
    MascotMessageState mascotState,
    String path,
  ) {
    final notifier = ref.read(mascotControllerProvider.notifier);
    final showHelpMenu = _helpMenuOpen && !mascotState.visible;
    final showMessage =
        !showHelpMenu && mascotState.visible && mascotState.message != null;
    final helpOptions = isSignedIn
        ? _buildSignedInHelpOptions(notifier)
        : _buildSignedOutHelpOptions(notifier);

    final media = MediaQuery.of(context);
    final isNarrowShellRoute =
        media.size.width < 800 &&
        _narrowBottomBarRoutes.any((p) => path.startsWith(p));
    final bottomOffset = isNarrowShellRoute
        ? narrowBottomBarHeight + media.padding.bottom + 16
        : 20.0;

    return Positioned(
      right: 20,
      bottom: bottomOffset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHelpMenu) ...[
            MascotSpeechBubble(
              text: 'How can I help?',
              onClose: () => setState(() => _helpMenuOpen = false),
              helpOptions: helpOptions,
            ),
            const SizedBox(height: 10),
          ] else if (showMessage) ...[
            MascotSpeechBubble(
              text: mascotState.message!,
              onClose: notifier.hide,
              actions: mascotState.actions,
            ),
            const SizedBox(height: 10),
          ],
          ClickableCursor(
            child: GestureDetector(
              onTap: () {
                if (showHelpMenu) {
                  setState(() => _helpMenuOpen = false);
                } else if (mascotState.visible) {
                  notifier.hide();
                } else {
                  setState(() => _helpMenuOpen = true);
                }
              },
              child: AnimatedBuilder(
                animation: _idleController,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(_idleController.value);
                  final bob = -6 * t;
                  final scale = 1.0 + 0.04 * t;
                  return Transform.translate(
                    offset: Offset(0, bob),
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
                child: const MascotAvatar(size: 56),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's fox mascot, rendered from a real illustration asset.
class MascotAvatar extends StatelessWidget {
  final double size;

  const MascotAvatar({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mascot_fox.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// Rounded speech bubble with a downward-pointing triangle aimed at the
/// mascot beneath it, and a close (X) button.
class MascotSpeechBubble extends StatelessWidget {
  final String text;
  final VoidCallback onClose;
  final double? width;
  final List<MascotAction>? actions;
  // When set, the bubble renders a short vertical list of tappable option
  // rows (the mascot's idle "quick help" menu) instead of the usual
  // single-message + action-buttons layout.
  final List<MascotHelpOption>? helpOptions;

  const MascotSpeechBubble({
    super.key,
    required this.text,
    required this.onClose,
    this.width,
    this.actions,
    this.helpOptions,
  });

  @override
  Widget build(BuildContext context) {
    final isHelpMenu = helpOptions != null && helpOptions!.isNotEmpty;
    final hasActions = !isHelpMenu && actions != null && actions!.isNotEmpty;
    final effectiveWidth =
        width ?? (isHelpMenu ? 264 : (hasActions ? 272 : 240));
    return SizedBox(
      width: effectiveWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(120),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ClickableCursor(
                      child: GestureDetector(
                        onTap: onClose,
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isHelpMenu) ...[
                  const SizedBox(height: 10),
                  for (var i = 0; i < helpOptions!.length; i++) ...[
                    if (i > 0) const SizedBox(height: 6),
                    _MascotHelpOptionRow(option: helpOptions![i]),
                  ],
                ] else if (hasActions) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 0; i < actions!.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _MascotActionButton(action: actions![i]),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          CustomPaint(
            size: const Size(16, 8),
            painter: _BubblePointerPainter(
              color: AppColors.surfaceElevated,
              borderColor: AppColors.border,
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

/// A single tappable row rendered inside [MascotSpeechBubble] when showing
/// the mascot's idle "quick help" menu, for a [MascotHelpOption].
class _MascotHelpOptionRow extends StatelessWidget {
  final MascotHelpOption option;

  const _MascotHelpOptionRow({required this.option});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: option.onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(option.icon, size: 15, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  option.label,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single button rendered inside [MascotSpeechBubble] for a [MascotAction].
class _MascotActionButton extends StatelessWidget {
  final MascotAction action;

  const _MascotActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final style = action.style;
    final isPrimary = style == MascotActionStyle.primary;
    final isText = style == MascotActionStyle.text;
    return ClickableCursor(
      child: GestureDetector(
        onTap: action.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: isText
              ? null
              : BoxDecoration(
                  color: isPrimary
                      ? AppColors.primary
                      : AppColors.primary.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                  border: isPrimary
                      ? null
                      : Border.all(color: AppColors.primary.withAlpha(80)),
                ),
          alignment: Alignment.center,
          child: Text(
            action.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isPrimary ? Colors.white : AppColors.primary,
              fontSize: 12,
              fontWeight: isText ? FontWeight.w500 : FontWeight.w600,
              decoration: isText ? TextDecoration.underline : null,
              decorationColor: AppColors.primary.withAlpha(120),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  _BubblePointerPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.7, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * 0.3, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderColor != borderColor;
}
