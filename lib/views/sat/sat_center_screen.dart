import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/sat_models.dart';
import '../../providers/providers.dart';
import '../../utils/sat_roadmap_logic.dart';
import '../../widgets/glass_card.dart';
import 'sat_trademark_notice.dart';

// The node row alternates left/right across a short cycle, giving the
// path a gentle wind rather than a straight line, without needing any
// global coordinate math (see _Connector below).
const _windFractions = [0.5, 0.74, 0.5, 0.26];

double _xFractionFor(int indexInUnit) =>
    _windFractions[indexInUnit % _windFractions.length];

/// The SAT Math Center roadmap at /sat: a winding path of lesson nodes,
/// grouped into unit banners, with completed/current/open/locked/coming
/// soon states driven by [computeRoadmapNodeStates].
class SatCenterScreen extends ConsumerStatefulWidget {
  const SatCenterScreen({super.key});

  @override
  ConsumerState<SatCenterScreen> createState() => _SatCenterScreenState();
}

class _SatCenterScreenState extends ConsumerState<SatCenterScreen> {
  String? _selectedLessonId;

  void _handleNodeTap({
    required String unitId,
    required SatRoadmapLessonSummary lesson,
    required SatRoadmapNodeState state,
  }) {
    switch (state) {
      case SatRoadmapNodeState.comingSoon:
        return;
      case SatRoadmapNodeState.locked:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Finish the previous lesson to unlock this one.'),
          ),
        );
        return;
      case SatRoadmapNodeState.completed:
      case SatRoadmapNodeState.current:
      case SatRoadmapNodeState.open:
        setState(() => _selectedLessonId = lesson.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roadmapAsync = ref.watch(satRoadmapProvider);
    final progress = ref.watch(satProgressProvider).valueOrNull ?? const [];
    final isStrategic = ref.watch(satIsStrategicPlanProvider);
    final completedLessonIds = progress
        .where((p) => p.completed)
        .map((p) => p.lessonId)
        .toSet();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSubtitle(),
                      const SizedBox(height: 24),
                      roadmapAsync.when(
                        data: (roadmap) => _buildRoadmap(
                          roadmap,
                          completedLessonIds,
                          isStrategic,
                        ),
                        loading: () => const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stackTrace) => Text(
                          'The SAT roadmap could not be loaded. Please try '
                          'again later.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        satTrademarkNotice,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmap(
    SatRoadmap roadmap,
    Set<String> completedLessonIds,
    bool isStrategic,
  ) {
    final flatLessons = [
      for (final unit in roadmap.units) ...unit.lessons,
    ];
    final states = computeRoadmapNodeStates(
      lessonsInOrder: flatLessons,
      completedLessonIds: completedLessonIds,
      isStrategic: isStrategic,
    );

    // The first time a current lesson is known, default the selection to
    // it so its card is already open, same as any later explicit tap.
    if (_selectedLessonId == null) {
      final currentIndex = states.indexOf(SatRoadmapNodeState.current);
      if (currentIndex != -1) _selectedLessonId = flatLessons[currentIndex].id;
    }

    final children = <Widget>[];
    var globalIndex = 0;
    for (final unit in roadmap.units) {
      final unitCompleted = unit.lessons
          .where((l) => completedLessonIds.contains(l.id))
          .length;
      children.add(
        _UnitBanner(
          title: unit.title,
          completed: unitCompleted,
          total: unit.lessons.length,
        ),
      );
      children.add(const SizedBox(height: 16));

      for (var i = 0; i < unit.lessons.length; i++) {
        final lesson = unit.lessons[i];
        final state = states[globalIndex];

        if (i > 0) {
          children.add(
            _Connector(from: _xFractionFor(i - 1), to: _xFractionFor(i)),
          );
        }

        children.add(
          SizedBox(
            height: 132,
            child: Align(
              alignment: Alignment(2 * _xFractionFor(i) - 1, 0),
              child: _RoadmapNode(
                title: lesson.title,
                state: state,
                onTap: () => _handleNodeTap(
                  unitId: unit.id,
                  lesson: lesson,
                  state: state,
                ),
              ),
            ),
          ),
        );

        final showCard =
            _selectedLessonId == lesson.id &&
            state != SatRoadmapNodeState.comingSoon &&
            state != SatRoadmapNodeState.locked;
        if (showCard) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: _LessonStartCard(
                lesson: lesson,
                onStart: () => context.push('/sat/${unit.id}/${lesson.id}'),
              ),
            ),
          );
        }

        globalIndex++;
      }
      children.add(const SizedBox(height: 20));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      floating: true,
      snap: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
        onPressed: () => context.canPop() ? context.pop() : context.go('/'),
      ),
      title: Text(
        'SAT Center',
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

  Widget _buildSubtitle() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.calculate_outlined,
              size: 17,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'SAT Math practice with short lessons and instant feedback. '
              'Questions are original and generally easier than the real '
              'exam, so use them to build skills, not to predict a score.',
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

// ─── Unit banner ─────────────────────────────────────────────────────────

class _UnitBanner extends StatelessWidget {
  final String title;
  final int completed;
  final int total;

  const _UnitBanner({
    required this.title,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.serif(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed of $total lessons',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            completed == total && total > 0
                ? Icons.emoji_events_rounded
                : Icons.calculate_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ],
      ),
    );
  }
}

// ─── Connector between two nodes ──────────────────────────────────────────

class _Connector extends StatelessWidget {
  final double from;
  final double to;

  const _Connector({required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, 48),
            painter: _ConnectorPainter(
              from: from,
              to: to,
              color: AppColors.border,
            ),
          );
        },
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final double from;
  final double to;
  final Color color;

  _ConnectorPainter({required this.from, required this.to, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final p1 = Offset(from * size.width, 0);
    final p2 = Offset(to * size.width, size.height);
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..cubicTo(p1.dx, size.height * 0.5, p2.dx, size.height * 0.5, p2.dx, p2.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.color != color;
}

// ─── Roadmap node ───────────────────────────────────────────────────────

class _NodeVisual {
  final Color background;
  final Color border;
  final IconData? icon;
  final Color iconColor;
  final double size;

  const _NodeVisual({
    required this.background,
    required this.border,
    required this.icon,
    required this.iconColor,
    required this.size,
  });
}

_NodeVisual _visualFor(SatRoadmapNodeState state) {
  switch (state) {
    case SatRoadmapNodeState.completed:
      return _NodeVisual(
        background: AppColors.emerald,
        border: AppColors.emerald,
        icon: Icons.check_rounded,
        iconColor: Colors.white,
        size: 56,
      );
    case SatRoadmapNodeState.current:
      return _NodeVisual(
        background: AppColors.primary,
        border: AppColors.primary,
        icon: Icons.play_arrow_rounded,
        iconColor: Colors.white,
        size: 64,
      );
    case SatRoadmapNodeState.open:
      return _NodeVisual(
        background: Colors.transparent,
        border: AppColors.primary,
        icon: Icons.auto_stories_outlined,
        iconColor: AppColors.primary,
        size: 56,
      );
    case SatRoadmapNodeState.locked:
      return _NodeVisual(
        background: AppColors.surfaceElevated,
        border: AppColors.border,
        icon: Icons.lock_outline_rounded,
        iconColor: AppColors.textMuted,
        size: 56,
      );
    case SatRoadmapNodeState.comingSoon:
      return _NodeVisual(
        background: AppColors.surfaceElevated,
        border: AppColors.border,
        icon: Icons.schedule_rounded,
        iconColor: AppColors.textMuted,
        size: 56,
      );
  }
}

String _nodeSemanticLabel(String title, SatRoadmapNodeState state) {
  switch (state) {
    case SatRoadmapNodeState.completed:
      return '$title. Completed.';
    case SatRoadmapNodeState.current:
      return '$title. Current lesson.';
    case SatRoadmapNodeState.open:
      return '$title. Open.';
    case SatRoadmapNodeState.locked:
      return '$title. Locked. Finish the previous lesson to unlock this one.';
    case SatRoadmapNodeState.comingSoon:
      return '$title. Coming soon.';
  }
}

class _RoadmapNode extends StatelessWidget {
  final String title;
  final SatRoadmapNodeState state;
  final VoidCallback onTap;

  const _RoadmapNode({
    required this.title,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visual = _visualFor(state);
    final label = _nodeSemanticLabel(title, state);

    Widget circle = Container(
      width: visual.size,
      height: visual.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: visual.background,
        border: Border.all(color: visual.border, width: 2),
      ),
      alignment: Alignment.center,
      child: visual.icon == null
          ? null
          : Icon(visual.icon, color: visual.iconColor, size: visual.size * 0.42),
    );

    if (state == SatRoadmapNodeState.current) {
      circle = _PulsingWrap(child: circle);
    }

    // Centred, 3-line-max title under every node, wide enough that a long
    // title like "Systems of Two Linear Equations" is not cut off, while
    // still staying clear of the connector path or a neighbouring node
    // even at a 360px wide screen.
    // Excluded from semantics: the node's existing explicit label already
    // includes the title and state, so this is purely a visual label and
    // must not merge into (and change) that announced text.
    final titleText = ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 150),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ),
    );

    if (state == SatRoadmapNodeState.comingSoon) {
      // Not tappable, and explicitly not a button: Semantics describes it
      // as a plain label so screen readers do not announce it as
      // interactive.
      return Semantics(
        label: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(opacity: 0.7, child: circle),
            const SizedBox(height: 6),
            titleText,
            const SizedBox(height: 2),
            ExcludeSemantics(
              child: Text(
                'Coming soon',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: circle,
            ),
          ),
          const SizedBox(height: 6),
          titleText,
        ],
      ),
    );
  }
}

/// Scales its child up and down forever, unless the platform's reduce
/// motion setting is on, in which case it renders statically instead.
class _PulsingWrap extends StatefulWidget {
  final Widget child;
  const _PulsingWrap({required this.child});

  @override
  State<_PulsingWrap> createState() => _PulsingWrapState();
}

class _PulsingWrapState extends State<_PulsingWrap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
      return widget.child;
    }
    if (!_controller.isAnimating) _controller.repeat(reverse: true);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + 0.06 * Curves.easeInOut.transform(_controller.value);
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}

// ─── Inline lesson card (title, summary, Start) ────────────────────────────

class _LessonStartCard extends StatelessWidget {
  final SatRoadmapLessonSummary lesson;
  final VoidCallback onStart;

  const _LessonStartCard({required this.lesson, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lesson.title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.summary,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ClickableCursor(
            child: GestureDetector(
              onTap: onStart,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Start',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
