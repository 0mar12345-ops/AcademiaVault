import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/lesson_data.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../widgets/glass_card.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class LessonListScreen extends ConsumerWidget {
  const LessonListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userLevel = Gamification.levelForXp(
      ref.watch(profileProvider).valueOrNull?.totalXp ?? 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSubtitle(context),
                const SizedBox(height: 20),
                ...kLessons.map(
                  (lesson) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _LessonCard(lesson: lesson, userLevel: userLevel),
                  ),
                ),
              ]),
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
        'Lessons',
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

  Widget _buildSubtitle(BuildContext context) {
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
              color: AppColors.teal.withAlpha(25),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.menu_book_outlined,
              size: 17,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Short, guided missions that walk you through one skill at a '
              'time — Vault checks in along the way.',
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

// ─── Lesson card ────────────────────────────────────────────────────────────

class _LessonCard extends ConsumerWidget {
  final Lesson lesson;
  final int userLevel;

  const _LessonCard({required this.lesson, required this.userLevel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked =
        lesson.requiredLevel != null && userLevel < lesson.requiredLevel!;
    final progressAsync = ref.watch(lessonProgressProvider(lesson.id));
    final progress = progressAsync.valueOrNull;
    final totalSteps = lesson.steps.length;
    final stepsDone = progress == null
        ? 0
        : (progress.completed ? totalSteps : progress.stepsCompleted);
    final started = stepsDone > 0;

    final card = Opacity(
      opacity: locked ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    locked
                        ? Icons.lock_rounded
                        : (progress?.completed ?? false)
                        ? Icons.check_circle_rounded
                        : Icons.menu_book_outlined,
                    size: 18,
                    color: AppColors.teal,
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              lesson.category,
                              style: TextStyle(
                                color: AppColors.primaryLight,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$totalSteps steps',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      if (locked) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Unlocks at Level ${lesson.requiredLevel}',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!locked)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
              ],
            ),
            if (!locked && started) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: totalSteps == 0 ? 0 : stepsDone / totalSteps,
                  minHeight: 5,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation(
                    (progress?.completed ?? false)
                        ? AppColors.emerald
                        : AppColors.teal,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                (progress?.completed ?? false)
                    ? 'Completed'
                    : '$stepsDone of $totalSteps steps',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (locked) return card;

    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/lessons/${lesson.id}'),
        child: card,
      ),
    );
  }
}
