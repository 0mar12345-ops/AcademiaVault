import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/quiz_data.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../services/quiz_progress_service.dart';
import '../../widgets/gamification_sync.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/mascot_companion.dart';

const _kCorrectMessages = [
  "Nice! That's right.",
  'Exactly right!',
  'Nailed it.',
  'Yes — spot on.',
  'Correct! Nice work.',
];

enum _OptionVisualState { neutral, correct, incorrect, dimmed }

// ─── Screen ───────────────────────────────────────────────────────────────────

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({required this.quizId, super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _rand = Random();
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  bool _finished = false;
  bool _alreadyCompleted = false;
  bool _xpAwarded = false;
  String _correctMessage = _kCorrectMessages.first;
  Timer? _autoAdvanceTimer;

  Quiz? get _quiz {
    for (final q in kQuizzes) {
      if (q.id == widget.quizId) return q;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    QuizProgressService.isCompleted(widget.quizId).then((completed) {
      if (mounted) setState(() => _alreadyCompleted = completed);
    });
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _selectAnswer(QuizQuestion question, int optionIndex) {
    if (_answered) return;
    final correct = optionIndex == question.correctIndex;
    setState(() {
      _selected = optionIndex;
      _answered = true;
      if (correct) {
        _score++;
        _correctMessage =
            _kCorrectMessages[_rand.nextInt(_kCorrectMessages.length)];
      }
    });
    if (correct) {
      _autoAdvanceTimer = Timer(const Duration(milliseconds: 1400), _advance);
    }
  }

  void _advance() {
    _autoAdvanceTimer?.cancel();
    final quiz = _quiz;
    if (quiz == null) return;
    if (_index + 1 >= quiz.questions.length) {
      _completeQuiz();
    } else {
      setState(() {
        _index++;
        _answered = false;
        _selected = null;
      });
    }
  }

  Future<void> _completeQuiz() async {
    if (!_alreadyCompleted) {
      await QuizProgressService.markCompleted(widget.quizId);
      final uid = ref.read(currentUidProvider);
      if (uid != null) {
        final fs = ref.read(firestoreServiceProvider);
        await fs.addXp(uid, Gamification.xpPerQuiz);
        await maybeAwardBonusXp(fs, uid);
      }
      _xpAwarded = true;
    }
    if (!mounted) return;
    setState(() {
      _finished = true;
      _alreadyCompleted = true;
    });
  }

  void _restart() {
    _autoAdvanceTimer?.cancel();
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _answered = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quiz = _quiz;
    final showMascot =
        ref.watch(profileProvider).valueOrNull?.showMascot ?? true;

    if (quiz == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar('Quiz'),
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
            ? _ResultsView(
                quiz: quiz,
                score: _score,
                showMascot: showMascot,
                xpAwarded: _xpAwarded,
                onRetry: _restart,
                onDone: () =>
                    context.canPop() ? context.pop() : context.go('/quizzes'),
              )
            : _questionView(quiz, showMascot),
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
      title: Text(
        title,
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

  Widget _questionView(Quiz quiz, bool showMascot) {
    final question = quiz.questions[_index];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProgressBar(current: _index, total: quiz.questions.length),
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
            _selected == question.correctIndex
                ? _QuizFeedbackPanel(
                    correct: true,
                    message: _correctMessage,
                    showMascot: showMascot,
                    onNext: null,
                  )
                : _QuizFeedbackPanel(
                    correct: false,
                    message: question.explanation,
                    showMascot: showMascot,
                    onNext: _advance,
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

// ─── Progress bar ───────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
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
            value: (current) / total,
            minHeight: 6,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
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

// ─── Feedback panel ─────────────────────────────────────────────────────────
// Shown after an answer is selected. With the mascot enabled it embeds a
// MascotAvatar in a speech-bubble-styled card (matching the pattern used by
// the post-signup guided tour); with the mascot disabled it falls back to a
// plain inline banner with the same information, no character or bubble
// chrome.

class _QuizFeedbackPanel extends StatelessWidget {
  final bool correct;
  final String message;
  final bool showMascot;
  final VoidCallback? onNext;

  const _QuizFeedbackPanel({
    required this.correct,
    required this.message,
    required this.showMascot,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final accent = correct ? AppColors.emerald : AppColors.rose;

    if (!showMascot) {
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
                  correct ? Icons.check_circle_rounded : Icons.info_rounded,
                  color: accent,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  correct ? 'Correct' : 'Not quite',
                  style: TextStyle(
                    color: accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            if (onNext != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _NextButton(onTap: onNext!),
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withAlpha(90)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
              Icon(
                correct ? Icons.check_circle_rounded : Icons.info_rounded,
                color: accent,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          if (onNext != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: _NextButton(onTap: onNext!),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NextButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Next',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Results view ───────────────────────────────────────────────────────────

class _ResultsView extends StatelessWidget {
  final Quiz quiz;
  final int score;
  final bool showMascot;
  final bool xpAwarded;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  const _ResultsView({
    required this.quiz,
    required this.score,
    required this.showMascot,
    required this.xpAwarded,
    required this.onRetry,
    required this.onDone,
  });

  String get _message {
    final pct = score / quiz.questions.length;
    if (pct == 1) {
      return "Perfect score! You clearly know this cold.";
    } else if (pct >= 0.8) {
      return "Strong finish — you've really got a handle on this.";
    } else if (pct >= 0.5) {
      return 'Solid effort. A little more review and this will be locked in.';
    }
    return "Good starting point — worth another pass through this one.";
  }

  @override
  Widget build(BuildContext context) {
    final total = quiz.questions.length;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showMascot) const MascotAvatar(size: 64),
            if (showMascot) const SizedBox(height: 16),
            Text(
              '$score / $total',
              style: AppFonts.serif(fontSize: 40, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Quiz complete',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              xpAwarded
                  ? '+${Gamification.xpPerQuiz} XP earned'
                  : 'Already completed — no additional XP this time',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
                          'Try Again',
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
                          'Back to Quizzes',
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
