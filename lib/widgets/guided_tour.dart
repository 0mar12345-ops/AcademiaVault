import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../providers/providers.dart';
import 'glass_card.dart';
import 'mascot_companion.dart';

/// Static [GlobalKey]s attached to the specific widget instances the guided
/// tour highlights. Since [AppShell] keeps every tab screen mounted at all
/// times via `IndexedStack`, these stay resolvable regardless of which tab
/// is currently active.
class TourKeys {
  TourKeys._();

  static final statsGrid = GlobalKey(debugLabel: 'tour_stats_grid');
  static final strategyNavItem = GlobalKey(debugLabel: 'tour_strategy_nav');
  static final matchmakerNavItem = GlobalKey(debugLabel: 'tour_matchmaker_nav');
  static final scholarshipsNavItem = GlobalKey(
    debugLabel: 'tour_scholarships_nav',
  );
  static final settingsGear = GlobalKey(debugLabel: 'tour_settings_gear');
}

class TourStep {
  final GlobalKey targetKey;
  final String text;
  final String route;

  const TourStep({
    required this.targetKey,
    required this.text,
    required this.route,
  });
}

final defaultTourSteps = <TourStep>[
  TourStep(
    targetKey: TourKeys.statsGrid,
    text:
        'This is your Vault — track subjects, achievements, and competitions here.',
    route: '/dashboard',
  ),
  TourStep(
    targetKey: TourKeys.strategyNavItem,
    text: 'Strategy Hub shows your Achievement Score and AI-powered tools.',
    route: '/dashboard',
  ),
  TourStep(
    targetKey: TourKeys.matchmakerNavItem,
    text: 'Find and register for real competitions here.',
    route: '/dashboard',
  ),
  TourStep(
    targetKey: TourKeys.scholarshipsNavItem,
    text: 'Track scholarships you are eligible for.',
    route: '/dashboard',
  ),
  TourStep(
    targetKey: TourKeys.settingsGear,
    text: 'Customize your profile, theme, and preferences here.',
    route: '/dashboard',
  ),
];

class TourState {
  final bool active;
  final int stepIndex;
  final List<TourStep> steps;

  const TourState({
    this.active = false,
    this.stepIndex = 0,
    this.steps = const [],
  });

  TourStep? get currentStep =>
      active && stepIndex >= 0 && stepIndex < steps.length
      ? steps[stepIndex]
      : null;
}

/// Drives the tour's step sequence. Pauses the floating [MascotCompanion]
/// while active so only one mascot instance is ever on screen.
class GuidedTourController extends StateNotifier<TourState> {
  final MascotController _mascot;

  GuidedTourController(this._mascot) : super(const TourState());

  void start(List<TourStep> steps) {
    if (steps.isEmpty) return;
    _mascot.pause();
    state = TourState(active: true, stepIndex: 0, steps: steps);
  }

  void next() {
    if (!state.active) return;
    final nextIndex = state.stepIndex + 1;
    if (nextIndex >= state.steps.length) {
      _finish();
    } else {
      state = TourState(active: true, stepIndex: nextIndex, steps: state.steps);
    }
  }

  void skip() => _finish();

  void _finish() {
    state = const TourState();
    _mascot.resume();
  }
}

final guidedTourControllerProvider =
    StateNotifierProvider<GuidedTourController, TourState>(
      (ref) =>
          GuidedTourController(ref.watch(mascotControllerProvider.notifier)),
    );

/// Mounted inside [AppShell] (which has router context): auto-starts the
/// tour the first time a user lands on the Vault post-onboarding, and keeps
/// the current route in sync with whatever step is active.
class GuidedTourSync extends ConsumerStatefulWidget {
  final Widget child;
  const GuidedTourSync({required this.child, super.key});

  @override
  ConsumerState<GuidedTourSync> createState() => _GuidedTourSyncState();
}

class _GuidedTourSyncState extends ConsumerState<GuidedTourSync> {
  String? _autoStartCheckedForUid;
  String? _lastSyncedRoute;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUidProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final tourState = ref.watch(guidedTourControllerProvider);

    if (uid != null && profile != null && _autoStartCheckedForUid != uid) {
      _autoStartCheckedForUid = uid;
      if (!profile.hasSeenTour) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref
                .read(guidedTourControllerProvider.notifier)
                .start(defaultTourSteps);
          }
        });
      }
    }

    final step = tourState.currentStep;
    if (step != null && _lastSyncedRoute != step.route) {
      _lastSyncedRoute = step.route;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            GoRouterState.of(context).matchedLocation != step.route) {
          context.go(step.route);
        }
      });
    } else if (step == null) {
      _lastSyncedRoute = null;
    }

    return widget.child;
  }
}

/// Global overlay (mounted once in main.dart) that dims the screen, cuts a
/// spotlight around the active step's target, and shows the step card with
/// Next/Got it. A persistent "Skip Tour" button is always visible.
class GuidedTourOverlay extends ConsumerStatefulWidget {
  const GuidedTourOverlay({super.key});

  @override
  ConsumerState<GuidedTourOverlay> createState() => _GuidedTourOverlayState();
}

class _GuidedTourOverlayState extends ConsumerState<GuidedTourOverlay> {
  Rect? _targetRect;
  int? _measuredForStep;

  void _measure(TourStep step, int index) {
    final renderObject = step.targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(guidedTourControllerProvider.notifier).next();
      });
      return;
    }
    final topLeft = renderObject.localToGlobal(Offset.zero);
    final rect = topLeft & renderObject.size;
    if (!mounted) return;
    setState(() {
      _targetRect = rect;
      _measuredForStep = index;
    });
  }

  void _skip() {
    final uid = ref.read(currentUidProvider);
    if (uid != null) {
      ref.read(firestoreServiceProvider).setHasSeenTour(uid, true);
    }
    ref.read(guidedTourControllerProvider.notifier).skip();
  }

  void _next(bool isLast) {
    if (isLast) {
      final uid = ref.read(currentUidProvider);
      if (uid != null) {
        ref.read(firestoreServiceProvider).setHasSeenTour(uid, true);
      }
    }
    ref.read(guidedTourControllerProvider.notifier).next();
  }

  @override
  Widget build(BuildContext context) {
    final tourState = ref.watch(guidedTourControllerProvider);
    final step = tourState.currentStep;

    if (step == null) {
      if (_measuredForStep != null) {
        _measuredForStep = null;
        _targetRect = null;
      }
      return const SizedBox.shrink();
    }

    if (_measuredForStep != tourState.stepIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _measure(step, tourState.stepIndex);
      });
      return const SizedBox.shrink();
    }

    final rect = _targetRect;
    if (rect == null) return const SizedBox.shrink();

    final screenSize = MediaQuery.sizeOf(context);
    final highlightRect = rect.inflate(8);
    final isLast = tourState.stepIndex == tourState.steps.length - 1;

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _SpotlightPainter(hole: highlightRect),
                size: screenSize,
              ),
            ),
          ),
          Positioned(
            left: highlightRect.left,
            top: highlightRect.top,
            width: highlightRect.width,
            height: highlightRect.height,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryLight, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGlow,
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: SafeArea(
              child: ClickableCursor(
                child: GestureDetector(
                  onTap: _skip,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withAlpha(230),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Skip Tour',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _TourStepCard(
            targetRect: highlightRect,
            screenSize: screenSize,
            step: step,
            stepNumber: tourState.stepIndex + 1,
            stepCount: tourState.steps.length,
            isLast: isLast,
            onNext: () => _next(isLast),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect hole;

  _SpotlightPainter({required this.hole});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(14)));
    canvas.drawPath(path, Paint()..color = Colors.black.withAlpha(150));
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.hole != hole;
}

class _TourStepCard extends StatelessWidget {
  final Rect targetRect;
  final Size screenSize;
  final TourStep step;
  final int stepNumber;
  final int stepCount;
  final bool isLast;
  final VoidCallback onNext;

  const _TourStepCard({
    required this.targetRect,
    required this.screenSize,
    required this.step,
    required this.stepNumber,
    required this.stepCount,
    required this.isLast,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    const cardWidth = 280.0;
    final width = math.min(cardWidth, screenSize.width - 32);
    final placeBelow = targetRect.bottom + 200 < screenSize.height;
    final top = placeBelow
        ? targetRect.bottom + 16
        : (targetRect.top - 200).clamp(16.0, screenSize.height - 220);
    final idealLeft = targetRect.center.dx - width / 2;
    final left = idealLeft.clamp(16.0, screenSize.width - width - 16);

    return Positioned(
      left: left,
      top: top,
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!placeBelow) _pointer(pointsDown: true),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(160),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const MascotAvatar(size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Vault',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$stepNumber / $stepCount',
                        style: TextStyle(
                          color: AppColors.primaryLight,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  step.text,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: onNext,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isLast ? 'Got it' : 'Next',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (placeBelow) _pointer(pointsDown: false),
        ],
      ),
    );
  }

  Widget _pointer({required bool pointsDown}) {
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Transform.rotate(
        angle: pointsDown ? 0 : math.pi,
        child: CustomPaint(
          size: const Size(16, 8),
          painter: _CardPointerPainter(),
        ),
      ),
    );
  }
}

class _CardPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.3, 0)
      ..lineTo(size.width * 0.7, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.surfaceElevated);
  }

  @override
  bool shouldRepaint(covariant _CardPointerPainter oldDelegate) => false;
}
