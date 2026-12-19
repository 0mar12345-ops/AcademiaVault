import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/quiz_data.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';

class StudyBattleLeaderboardScreen extends ConsumerStatefulWidget {
  final String quizId;

  const StudyBattleLeaderboardScreen({required this.quizId, super.key});

  @override
  ConsumerState<StudyBattleLeaderboardScreen> createState() =>
      _StudyBattleLeaderboardScreenState();
}

class _StudyBattleLeaderboardScreenState
    extends ConsumerState<StudyBattleLeaderboardScreen> {
  int _tab = 0; // 0 = All-time, 1 = Weekly

  Quiz? get _quiz {
    for (final q in kQuizzes) {
      if (q.id == widget.quizId) return q;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final quiz = _quiz;
    final uid = ref.watch(currentUidProvider);
    final allTime =
        ref
            .watch(studyBattleAllTimeLeaderboardProvider(widget.quizId))
            .valueOrNull ??
        const <StudyBattleResult>[];
    final weekly =
        ref
            .watch(studyBattleWeeklyLeaderboardProvider(widget.quizId))
            .valueOrNull ??
        const <StudyBattleResult>[];
    final entries = _tab == 0 ? allTime : weekly;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/quizzes'),
          ),
        ),
        title: Text(
          quiz?.title ?? 'Battle Leaderboard',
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
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            _LeaderboardTabs(
              selected: _tab,
              onSelect: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 10),
            Text(
              'Names shown are chosen by students. Join from Settings.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                alignment: Alignment.center,
                child: Text(
                  _tab == 0
                      ? 'No battle results yet. Be the first!'
                      : 'No battles in the last 7 days yet.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...entries.asMap().entries.map(
                (e) => _BattleLeaderboardEntry(
                  rank: e.key + 1,
                  result: e.value,
                  isMe: uid != null && e.value.uid == uid,
                  topScore: entries.first.score,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── All-time / Weekly toggle ───────────────────────────────────────────────
// Hand-rolled pill toggle (no TabBar precedent in this codebase), matching
// the _FilterTabs pattern used on gci_screen.dart.

class _LeaderboardTabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;

  const _LeaderboardTabs({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const labels = ['All-Time', 'This Week'];
    return Row(
      children: List.generate(labels.length, (i) {
        final active = i == selected;
        return ClickableCursor(
          child: GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.primaryGlow
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  color: active ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ─── Leaderboard row ─────────────────────────────────────────────────────────
// Rank is derived from list index (never stored), gold styling for top 3 —
// same visual pattern as gci_screen.dart's _LeaderboardEntry.

class _BattleLeaderboardEntry extends StatelessWidget {
  final int rank;
  final StudyBattleResult result;
  final bool isMe;
  final int topScore;

  const _BattleLeaderboardEntry({
    required this.rank,
    required this.result,
    required this.isMe,
    required this.topScore,
  });

  @override
  Widget build(BuildContext context) {
    final barValue = topScore == 0 ? 0.0 : result.score / topScore;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primaryGlow : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe ? AppColors.primary.withAlpha(100) : AppColors.border,
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    color: rank <= 3 ? AppColors.gold : AppColors.textMuted,
                    fontSize: rank <= 3 ? 13 : 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isMe
                      ? '${result.resolvedDisplayName} (You)'
                      : result.resolvedDisplayName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isMe ? AppColors.primary : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${result.score}',
                style: TextStyle(
                  color: AppColors.amber,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: barValue.clamp(0.0, 1.0),
              minHeight: 3,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                isMe ? AppColors.primary : AppColors.amber,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${result.correctCount}/${result.totalQuestions} correct',
            style: TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
