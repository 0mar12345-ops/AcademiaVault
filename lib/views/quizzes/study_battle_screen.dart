import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/quiz_data.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';

const _kQuestionSeconds = 15;
const _kTickMs = 100;
const _kBaseCorrectPoints = 10;
const _kMaxSpeedBonus = 5;
const _kFlashDurationMs = 1600;

enum _OptionVisualState { neutral, correct, incorrect, dimmed }

class _BattleQuestionRecord {
  final bool correct;
  final int pointsEarned;
  final double timeTakenSeconds;

  const _BattleQuestionRecord({
    required this.correct,
    required this.pointsEarned,
    required this.timeTakenSeconds,
  });
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class StudyBattleScreen extends ConsumerStatefulWidget {
  final String quizId;

  const StudyBattleScreen({required this.quizId, super.key});

  @override
  ConsumerState<StudyBattleScreen> createState() => _StudyBattleScreenState();
}

class _StudyBattleScreenState extends ConsumerState<StudyBattleScreen> {
  int _index = 0;
  int? _selected;
  bool _answered = false;
  bool _finished = false;
  bool _resultSaved = false;
  double _timeRemaining = _kQuestionSeconds.toDouble();
  Timer? _ticker;
  Timer? _advanceTimer;
  bool? _lastCorrect;
  int? _lastPointsEarned;
  int? _lastSpeedBonus;
  final List<_BattleQuestionRecord> _records = [];

  Quiz? get _quiz {
    for (final q in kQuizzes) {
      if (q.id == widget.quizId) return q;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _ticker?.cancel();
    _timeRemaining = _kQuestionSeconds.toDouble();
    _ticker = Timer.periodic(const Duration(milliseconds: _kTickMs), (_) {
      if (!mounted) return;
      final next = _timeRemaining - _kTickMs / 1000;
      if (next <= 0) {
        setState(() => _timeRemaining = 0);
        _handleTimeout();
        return;
      }
      setState(() => _timeRemaining = next);
    });
  }

  void _handleTimeout() {
    if (_answered) return;
    _ticker?.cancel();
    setState(() {
      _answered = true;
      _selected = null;
      _lastCorrect = false;
      _lastPointsEarned = 0;
      _lastSpeedBonus = 0;
      _records.add(
        _BattleQuestionRecord(
          correct: false,
          pointsEarned: 0,
          timeTakenSeconds: _kQuestionSeconds.toDouble(),
        ),
      );
    });
    _advanceTimer = Timer(
      const Duration(milliseconds: _kFlashDurationMs),
      _advance,
    );
  }

  void _selectAnswer(QuizQuestion question, int optionIndex) {
    if (_answered) return;
    _ticker?.cancel();
    final correct = optionIndex == question.correctIndex;
    final secondsRemaining = _timeRemaining.clamp(
      0.0,
      _kQuestionSeconds.toDouble(),
    );
    final speedBonus = correct
        ? (_kMaxSpeedBonus * (secondsRemaining / _kQuestionSeconds)).round()
        : 0;
    final points = correct ? _kBaseCorrectPoints + speedBonus : 0;
    setState(() {
      _selected = optionIndex;
      _answered = true;
      _lastCorrect = correct;
      _lastPointsEarned = points;
      _lastSpeedBonus = speedBonus;
      _records.add(
        _BattleQuestionRecord(
          correct: correct,
          pointsEarned: points,
          timeTakenSeconds: _kQuestionSeconds - secondsRemaining,
        ),
      );
    });
    _advanceTimer = Timer(
      const Duration(milliseconds: _kFlashDurationMs),
      _advance,
    );
  }

  void _advance() {
    final quiz = _quiz;
    if (quiz == null) return;
    if (_index + 1 >= quiz.questions.length) {
      _completeBattle();
    } else {
      setState(() {
        _index++;
        _answered = false;
        _selected = null;
        _lastCorrect = null;
        _lastPointsEarned = null;
        _lastSpeedBonus = null;
      });
      _startTimer();
    }
  }

  Future<void> _completeBattle() async {
    setState(() => _finished = true);
    if (_resultSaved) return;
    _resultSaved = true;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final profile = ref.read(profileProvider).valueOrNull;
    // The battle result above is already shown locally from _totalScore /
    // _correctCount, independent of this write. An opted-out student still
    // gets their result, they just never get a publicly readable leaderboard
    // document - no real name is ever written here either way.
    final optedIn = profile?.leaderboardOptIn ?? false;
    final leaderboardName = profile?.leaderboardName;
    if (!optedIn || leaderboardName == null || leaderboardName.isEmpty) {
      return;
    }
    try {
      await ref
          .read(firestoreServiceProvider)
          .saveStudyBattleResult(
            uid: uid,
            quizId: widget.quizId,
            score: _totalScore,
            correctCount: _correctCount,
            totalQuestions: _records.length,
            leaderboardName: leaderboardName,
          );
    } catch (_) {
      // Non-fatal — the battle result itself is already shown locally even
      // if the leaderboard write fails (e.g. offline).
    }
  }

  int get _totalScore =>
      _records.fold(0, (sum, r) => sum + r.pointsEarned);
  int get _correctCount => _records.where((r) => r.correct).length;
  double get _averageTimeSeconds => _records.isEmpty
      ? 0
      : _records.fold(0.0, (sum, r) => sum + r.timeTakenSeconds) /
            _records.length;

  void _restart() {
    _ticker?.cancel();
    _advanceTimer?.cancel();
    setState(() {
      _index = 0;
      _selected = null;
      _answered = false;
      _finished = false;
      _resultSaved = false;
      _records.clear();
      _lastCorrect = null;
      _lastPointsEarned = null;
      _lastSpeedBonus = null;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = _quiz;
    if (quiz == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar('Battle'),
        body: Center(
          child: Text(
            'Quiz not found.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(quiz.title),
      body: SafeArea(
        child: _finished
            ? _BattleResultsView(
                quiz: quiz,
                totalScore: _totalScore,
                correctCount: _correctCount,
                averageTimeSeconds: _averageTimeSeconds,
                onRetry: _restart,
                onDone: () =>
                    context.canPop() ? context.pop() : context.go('/quizzes'),
                onViewLeaderboard: () =>
                    context.push('/quizzes/${quiz.id}/leaderboard'),
              )
            : _questionView(quiz),
      ),
    );
  }

  PreferredSizeWidget _appBar(String title) {
    return AppBar(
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
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.amber.withAlpha(25),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.amber.withAlpha(80)),
            ),
            child: Text(
              'BATTLE',
              style: TextStyle(
                color: AppColors.amber,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _questionView(Quiz quiz) {
    final question = quiz.questions[_index];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BattleHeader(
            current: _index,
            total: quiz.questions.length,
            timeRemaining: _timeRemaining,
          ),
          const SizedBox(height: 20),
          Text(
            question.question,
            style: AppFonts.serif(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                text: question.options[i],
                state: _optionState(question, i),
                onTap: () => _selectAnswer(question, i),
              ),
            ),
          if (_answered) ...[
            const SizedBox(height: 8),
            _BattleFeedbackPanel(
              correct: _lastCorrect ?? false,
              pointsEarned: _lastPointsEarned ?? 0,
              speedBonus: _lastSpeedBonus ?? 0,
              wasAnswered: _selected != null,
              explanation: question.explanation,
            ),
          ],
        ],
      ),
    );
  }

  _OptionVisualState _optionState(QuizQuestion question, int index) {
    if (!_answered) return _OptionVisualState.neutral;
    if (index == question.correctIndex) return _OptionVisualState.correct;
    if (index == _selected) return _OptionVisualState.incorrect;
    return _OptionVisualState.dimmed;
  }
}

// ─── Header: progress + countdown timer ────────────────────────────────────

class _BattleHeader extends StatelessWidget {
  final int current;
  final int total;
  final double timeRemaining;

  const _BattleHeader({
    required this.current,
    required this.total,
    required this.timeRemaining,
  });

  Color get _timerColor {
    final frac = timeRemaining / _kQuestionSeconds;
    if (frac > 0.6) return AppColors.emerald;
    if (frac > 0.3) return AppColors.amber;
    return AppColors.rose;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${current + 1} of $total',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: current / total,
                  minHeight: 6,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: (timeRemaining / _kQuestionSeconds).clamp(0.0, 1.0),
                strokeWidth: 4,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(_timerColor),
              ),
              Text(
                '${timeRemaining.ceil()}',
                style: TextStyle(
                  color: _timerColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Option tile ────────────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final String text;
  final _OptionVisualState state;
  final VoidCallback onTap;

  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.border;
    Color bgColor = AppColors.surfaceElevated;
    Color textColor = AppColors.textPrimary;
    Widget? trailing;
    double opacity = 1;

    switch (state) {
      case _OptionVisualState.neutral:
        break;
      case _OptionVisualState.correct:
        borderColor = AppColors.emerald;
        bgColor = AppColors.emerald.withAlpha(20);
        textColor = AppColors.emerald;
        trailing = Icon(
          Icons.check_circle_rounded,
          color: AppColors.emerald,
          size: 18,
        );
        break;
      case _OptionVisualState.incorrect:
        borderColor = AppColors.rose;
        bgColor = AppColors.rose.withAlpha(20);
        textColor = AppColors.rose;
        trailing = Icon(Icons.cancel_rounded, color: AppColors.rose, size: 18);
        break;
      case _OptionVisualState.dimmed:
        opacity = 0.5;
        break;
    }

    return Opacity(
      opacity: opacity,
      child: ClickableCursor(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Per-question feedback flash (with speed-bonus breakdown) ─────────────

class _BattleFeedbackPanel extends StatelessWidget {
  final bool correct;
  final int pointsEarned;
  final int speedBonus;
  final bool wasAnswered;
  final String explanation;

  const _BattleFeedbackPanel({
    required this.correct,
    required this.pointsEarned,
    required this.speedBonus,
    required this.wasAnswered,
    required this.explanation,
  });

  @override
  Widget build(BuildContext context) {
    final accent = correct ? AppColors.emerald : AppColors.rose;
    final basePoints = pointsEarned - speedBonus;
    String scoreLine;
    if (correct) {
      scoreLine = speedBonus > 0
          ? '+$basePoints base +$speedBonus speed = $pointsEarned points'
          : '+$basePoints base = $pointsEarned points';
    } else {
      scoreLine = wasAnswered ? '0 points — not quite' : "0 points — time's up";
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withAlpha(16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.bolt_rounded : Icons.info_rounded,
                color: accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                correct
                    ? 'Correct'
                    : (wasAnswered ? 'Not quite' : "Time's up"),
                style: TextStyle(
                  color: accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                scoreLine,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Results summary ────────────────────────────────────────────────────────

class _BattleResultsView extends StatelessWidget {
  final Quiz quiz;
  final int totalScore;
  final int correctCount;
  final double averageTimeSeconds;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final VoidCallback onViewLeaderboard;

  const _BattleResultsView({
    required this.quiz,
    required this.totalScore,
    required this.correctCount,
    required this.averageTimeSeconds,
    required this.onRetry,
    required this.onDone,
    required this.onViewLeaderboard,
  });

  @override
  Widget build(BuildContext context) {
    final total = quiz.questions.length;
    final incorrect = total - correctCount;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 48),
            const SizedBox(height: 12),
            Text(
              '$totalScore',
              style: AppFonts.serif(fontSize: 40, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'points',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Correct',
                    value: '$correctCount / $total',
                    color: AppColors.emerald,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'Incorrect',
                    value: '$incorrect / $total',
                    color: AppColors.rose,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'Avg time',
                    value: '${averageTimeSeconds.toStringAsFixed(1)}s',
                    color: AppColors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ClickableCursor(
                child: GestureDetector(
                  onTap: onViewLeaderboard,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.leaderboard_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'View Leaderboard',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: onRetry,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Battle Again',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: onDone,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
