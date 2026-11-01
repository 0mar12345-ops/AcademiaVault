import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/lesson_data.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../services/lesson_progress_service.dart';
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

class LessonScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const LessonScreen({required this.lessonId, super.key});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  final _rand = Random();
  final _reflectionController = TextEditingController();

  int _index = 0;
  int? _selected;
  bool _answered = false;
  bool _finished = false;
  bool _loadingProgress = true;
  bool _alreadyCompleted = false;
  bool _xpAwarded = false;
  String _correctMessage = _kCorrectMessages.first;
  Timer? _autoAdvanceTimer;

  Lesson? get _lesson {
    for (final l in kLessons) {
      if (l.id == widget.lessonId) return l;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _reflectionController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final lesson = _lesson;
    if (lesson == null) {
      if (mounted) setState(() => _loadingProgress = false);
      return;
    }
    final steps = await LessonProgressService.stepsCompleted(widget.lessonId);
    final completed = await LessonProgressService.isCompleted(widget.lessonId);
    if (!mounted) return;
    final resumeIndex = completed ? 0 : steps.clamp(0, lesson.steps.length - 1);
    if (lesson.steps[resumeIndex].type == LessonStepType.reflectionPrompt) {
      _reflectionController.text = await LessonProgressService.loadReflection(
        widget.lessonId,
        resumeIndex,
      );
    }
    if (!mounted) return;
    setState(() {
      _index = resumeIndex;
      _alreadyCompleted = completed;
      _loadingProgress = false;
    });
  }

  void _selectAnswer(LessonStep step, int optionIndex) {
    if (_answered) return;
    final question = step.question!;
    final correct = optionIndex == question.correctIndex;
    setState(() {
      _selected = optionIndex;
      _answered = true;
      if (correct) {
        _correctMessage =
            _kCorrectMessages[_rand.nextInt(_kCorrectMessages.length)];
      }
    });
    if (correct) {
      _autoAdvanceTimer = Timer(const Duration(milliseconds: 1400), _advance);
    }
  }

  Future<void> _advance() async {
    _autoAdvanceTimer?.cancel();
    final lesson = _lesson;
    if (lesson == null) return;

    final step = lesson.steps[_index];
    if (step.type == LessonStepType.reflectionPrompt) {
      await LessonProgressService.saveReflection(
        widget.lessonId,
        _index,
        _reflectionController.text.trim(),
      );
    }

    final nextIndex = _index + 1;
    await LessonProgressService.saveStepsCompleted(widget.lessonId, nextIndex);

    if (nextIndex >= lesson.steps.length) {
      await _completeLesson();
      return;
    }

    if (!mounted) return;
    setState(() {
      _index = nextIndex;
      _answered = false;
      _selected = null;
    });
    if (lesson.steps[nextIndex].type == LessonStepType.reflectionPrompt) {
      _reflectionController.text = await LessonProgressService.loadReflection(
        widget.lessonId,
        nextIndex,
      );
    }
  }

  Future<void> _completeLesson() async {
    await LessonProgressService.markCompleted(widget.lessonId);
    if (!_alreadyCompleted) {
      final uid = ref.read(currentUidProvider);
      if (uid != null) {
        final fs = ref.read(firestoreServiceProvider);
        await fs.addXp(uid, Gamification.xpPerLesson);
        await maybeAwardBonusXp(fs, uid);
      }
      _xpAwarded = true;
    }
    if (!mounted) return;
    final showMascot =
        ref.read(profileProvider).valueOrNull?.showMascot ?? true;
    if (showMascot) {
      ref
          .read(mascotControllerProvider.notifier)
          .showMessage(
            "You finished the lesson — nice work!",
            autoHide: const Duration(seconds: 4),
          );
    }
    setState(() {
      _finished = true;
      _alreadyCompleted = true;
    });
  }

  void _restart() {
    _autoAdvanceTimer?.cancel();
    setState(() {
      _index = 0;
      _selected = null;
      _answered = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    final showMascot =
        ref.watch(profileProvider).valueOrNull?.showMascot ?? true;

    if (lesson == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar('Lesson'),
        body: Center(
          child: Text(
            'Lesson not found.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ),
      );
    }

    if (_loadingProgress) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar(lesson.title),
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(lesson.title),
      body: SafeArea(
        child: _finished
            ? _LessonResultsView(
                lesson: lesson,
                showMascot: showMascot,
                xpAwarded: _xpAwarded,
                onRetry: _restart,
                onDone: () =>
                    context.canPop() ? context.pop() : context.go('/lessons'),
              )
            : _stepView(lesson, showMascot),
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
              context.canPop() ? context.pop() : context.go('/lessons'),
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

  Widget _stepView(Lesson lesson, bool showMascot) {
    final step = lesson.steps[_index];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProgressBar(current: _index, total: lesson.steps.length),
          const SizedBox(height: 20),
          switch (step.type) {
            LessonStepType.infoCard => _InfoCardStep(
              step: step,
              onNext: _advance,
            ),
            LessonStepType.miniQuestion => _miniQuestionView(step, showMascot),
            LessonStepType.reflectionPrompt => _ReflectionStep(
              step: step,
              controller: _reflectionController,
              onNext: _advance,
            ),
          },
        ],
      ),
    );
  }

  Widget _miniQuestionView(LessonStep step, bool showMascot) {
    final question = step.question!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              onTap: () => _selectAnswer(step, i),
            ),
          ),
        if (_answered) ...[
          const SizedBox(height: 8),
          _selected == question.correctIndex
              ? _StepFeedbackPanel(
                  correct: true,
                  message: _correctMessage,
                  showMascot: showMascot,
                  onNext: null,
                )
              : _StepFeedbackPanel(
                  correct: false,
                  message: question.explanation,
                  showMascot: showMascot,
                  onNext: _advance,
                ),
        ],
      ],
    );
  }

  _OptionVisualState _optionState(dynamic question, int index) {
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
          'Step ${current + 1} of $total',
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
    );
  }
}

// ─── Info card step ─────────────────────────────────────────────────────────

class _InfoCardStep extends StatelessWidget {
  final LessonStep step;
  final VoidCallback onNext;

  const _InfoCardStep({required this.step, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.heading!,
          style: AppFonts.serif(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Text(
          step.body!,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        if (step.keyPoint != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withAlpha(90)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: AppColors.primary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    step.keyPoint!,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerRight,
          child: _NextButton(label: 'Next', onTap: onNext),
        ),
      ],
    );
  }
}

// ─── Reflection prompt step ─────────────────────────────────────────────────

class _ReflectionStep extends StatelessWidget {
  final LessonStep step;
  final TextEditingController controller;
  final VoidCallback onNext;

  const _ReflectionStep({
    required this.step,
    required this.controller,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick reflection',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          step.prompt!,
          style: AppFonts.serif(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Just for you — this isn't graded.",
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: controller,
            maxLines: 5,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
              hintText: 'Type a few sentences…',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerRight,
          child: _NextButton(label: 'Continue', onTap: onNext),
        ),
      ],
    );
  }
}

// ─── Option tile (mini-question) ────────────────────────────────────────────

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
// Mirrors the quiz system's mascot-aware feedback panel: with the mascot
// enabled it embeds a MascotAvatar in a speech-bubble-styled card; with it
// disabled, a plain inline banner with the same information.

class _StepFeedbackPanel extends StatelessWidget {
  final bool correct;
  final String message;
  final bool showMascot;
  final VoidCallback? onNext;

  const _StepFeedbackPanel({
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
                child: _NextButton(label: 'Next', onTap: onNext!),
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
              child: _NextButton(label: 'Next', onTap: onNext!),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NextButton({required this.label, required this.onTap});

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
          child: Text(
            label,
            style: const TextStyle(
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

class _LessonResultsView extends StatelessWidget {
  final Lesson lesson;
  final bool showMascot;
  final bool xpAwarded;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  const _LessonResultsView({
    required this.lesson,
    required this.showMascot,
    required this.xpAwarded,
    required this.onRetry,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showMascot) const MascotAvatar(size: 64),
            if (showMascot) const SizedBox(height: 16),
            Text(
              'Lesson complete',
              style: AppFonts.serif(fontSize: 26, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              xpAwarded
                  ? '+${Gamification.xpPerLesson} XP earned'
                  : 'Already completed — no additional XP this time',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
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
                "You worked through \"${lesson.title}\" start to finish. "
                'Come back any time to run through it again.',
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
                          'Go Through Again',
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
                          'Back to Lessons',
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
