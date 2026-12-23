import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/sat_models.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';
import 'sat_trademark_notice.dart';

/// The SAT Math Center landing page at /sat: lists the roadmap's units and
/// lessons as simple tappable rows, with a tick next to any lesson the
/// student has already completed.
class SatCenterScreen extends ConsumerWidget {
  const SatCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmapAsync = ref.watch(satRoadmapProvider);
    final progress = ref.watch(satProgressProvider).valueOrNull ?? const [];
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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSubtitle(),
                      const SizedBox(height: 20),
                      roadmapAsync.when(
                        data: (roadmap) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final unit in roadmap.units) ...[
                              _UnitHeader(title: unit.title),
                              const SizedBox(height: 10),
                              for (final lesson in unit.lessons)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _LessonRow(
                                    unitId: unit.id,
                                    lesson: lesson,
                                    completed: completedLessonIds.contains(
                                      lesson.id,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                            ],
                          ],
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
              'Short, focused SAT Math lessons with instant feedback. '
              'Work through each one at your own pace.',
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

class _UnitHeader extends StatelessWidget {
  final String title;

  const _UnitHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final String unitId;
  final SatRoadmapLessonSummary lesson;
  final bool completed;

  const _LessonRow({
    required this.unitId,
    required this.lesson,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/sat/$unitId/${lesson.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.calculate_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.summary,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              completed
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.emerald,
                      size: 20,
                    )
                  : Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
