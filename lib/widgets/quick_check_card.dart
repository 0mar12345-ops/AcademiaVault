import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import '../core/theme.dart';
import '../utils/coach_currency_sanitizer.dart';
import '../utils/coach_response_parser.dart';
import 'chunky_button.dart';
import 'glass_card.dart';

/// Whether answering a quiz question correctly should award its XP: only
/// when the choice is correct and this question's index has never had its
/// XP awarded before (checked against Firestore-persisted state, not just
/// in-memory state, so a remount never re-awards). Pure decision logic,
/// kept separate from the widget and from Firestore so it can be unit
/// tested on its own.
bool shouldAwardQuizAnswerXp({
  required bool isCorrect,
  required bool alreadyAwarded,
}) => isCorrect && !alreadyAwarded;

const _letters = ['A', 'B', 'C', 'D'];

// A clear sky blue, distinct from AppColors.teal's other uses elsewhere in
// the app, so Quick check reads as part of the same colourful family as
// Key idea (amber), Steps (violet), and Result (emerald) rather than the
// pale grey-blue the shared teal token read as at this card's old, much
// lower tint opacity.
// Not private: exposed so a unit test can compute its WCAG contrast ratio
// against the card fill it actually renders on top of.
const Color quickCheckAccent = Color(0xFF38BDF8);

// Text drawn directly on the card's pale tinted fill (the title and the
// "Question N of 3" counter) needs its own colour, separate from
// quickCheckAccent: that bright sky blue is only readable on the card fill
// in dark mode, where the tint sits on a near-black background. In light
// mode the same tint blends toward a near-white fill, and the bright blue
// drops to roughly 1.8:1 contrast there, well under WCAG AA's 4.5:1. A
// fixed darker blue would fail the opposite way in dark mode (roughly
// 2.5:1 against the near-black tint), so this picks per theme: a dark,
// near-navy blue in light mode, the original bright accent in dark mode
// (already a comfortable ~6.9:1 there). The icon circle, border, and
// progress dots stay on the bright accent in both modes, as requested.
Color get quickCheckTextAccent =>
    AppColors.isLight ? const Color(0xFF0369A1) : quickCheckAccent;

// Solid warm amber fill (not alpha-blended, so this reads the same
// regardless of theme or what sits behind the card) with near-black warm
// brown text, replacing the old translucent gold fill + bright gold text
// (too low contrast at 10px on the card's blue tint).
const Color xpChipFill = Color(0xFFF59E0B);
const Color xpChipTextColor = Color(0xFF451A03);

// Soft, mutually distinct tints for the four letter badges (A to D) in
// their neutral, not-yet-answered state, so the options read as visually
// differentiated instead of four identical grey circles. The badge's own
// letter stays AppColors.textPrimary regardless of which tint is behind
// it, so none of these need to be tuned for text contrast individually.
// Locked correct/wrong states override both the fill and the text colour
// below, unchanged in meaning.
const List<Color> _letterTints = [
  Color(0xFF38BDF8), // A - sky blue
  Color(0xFFA78BFA), // B - violet
  Color(0xFFF472B6), // C - pink
  Color(0xFFFB923C), // D - orange
];

/// Card for the AI Coach's "Quick check" mini quiz: 1 to a few multiple
/// choice questions shown one at a time, each with exactly one attempt.
/// Purely local state for the quiz interaction itself: tapping a choice
/// never calls AiCoachService or Gemini, and never touches a usage
/// counter. [onAnswer] (if given) is called at most once per question
/// index, the moment a fresh (not pre-answered) question is tapped, with
/// the question index and the chosen choice index - the caller (not this
/// widget) is responsible for persisting the answer and deciding whether
/// to award and persist XP, so this widget has no Firestore/Riverpod
/// dependency of its own. [initialAnswers] carries any answer the student
/// already gave in an earlier session (survives reload/remount): those
/// questions render already locked, in their resolved state, and never
/// call [onAnswer] again, no matter how many times they're tapped.
class QuickCheckCard extends StatefulWidget {
  final QuickCheckSet quickCheckSet;
  final Set<int> alreadyAwardedIndexes;
  final Map<int, int> initialAnswers;
  final void Function(int questionIndex, int chosenIndex)? onAnswer;

  const QuickCheckCard({
    super.key,
    required this.quickCheckSet,
    this.alreadyAwardedIndexes = const {},
    this.initialAnswers = const {},
    this.onAnswer,
  });

  @override
  State<QuickCheckCard> createState() => _QuickCheckCardState();
}

class _QuickCheckCardState extends State<QuickCheckCard> {
  late final List<int?> _selected = List.generate(
    widget.quickCheckSet.questions.length,
    (i) => widget.initialAnswers[i],
  );
  late int _index = _firstUnanswered();
  late bool _showResult =
      _selected.isNotEmpty && _selected.every((s) => s != null);

  int get _total => widget.quickCheckSet.questions.length;

  int _firstUnanswered() {
    for (var i = 0; i < _selected.length; i++) {
      if (_selected[i] == null) return i;
    }
    return _selected.isEmpty ? 0 : _selected.length - 1;
  }

  int get _remainingAwardable => List.generate(
    _total,
    (i) => i,
  ).where((i) => !widget.alreadyAwardedIndexes.contains(i)).length;

  void _tap(int choiceIndex) {
    if (_selected[_index] != null) return;
    setState(() => _selected[_index] = choiceIndex);
    widget.onAnswer?.call(_index, choiceIndex);
  }

  void _next() {
    if (_index < _total - 1) {
      setState(() => _index++);
    } else {
      setState(() => _showResult = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = quickCheckAccent;
    final textAccent = quickCheckTextAccent;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // 40, not the old 16, to match the ~16% tint opacity every other
        // Problem Breakdown card (Key idea, Steps, Result) already uses.
        color: accent.withAlpha(40),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(140), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.track_changes_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Quick check',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textAccent,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (!_showResult && _remainingAwardable > 0)
                _XpChip(text: 'Up to +${_remainingAwardable * 10} XP'),
            ],
          ),
          const SizedBox(height: 14),
          if (_showResult)
            _ResultTile(
              correctCount: _selected.asMap().entries.where((e) {
                final q = widget.quickCheckSet.questions[e.key];
                return e.value == q.correctIndex;
              }).length,
              total: _total,
              xpEarned: widget.alreadyAwardedIndexes.length * 10,
            )
          else
            _QuestionBody(
              index: _index,
              total: _total,
              quickCheck: widget.quickCheckSet.questions[_index],
              selected: _selected[_index],
              accent: accent,
              textAccent: textAccent,
              onTap: _tap,
              onNext: _next,
            ),
        ],
      ),
    );
  }
}

class _XpChip extends StatelessWidget {
  final String text;
  const _XpChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: xpChipFill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: xpChipTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuestionBody extends StatelessWidget {
  final int index;
  final int total;
  final QuickCheck quickCheck;
  final int? selected;
  final Color accent;
  final Color textAccent;
  final ValueChanged<int> onTap;
  final VoidCallback onNext;

  const _QuestionBody({
    required this.index,
    required this.total,
    required this.quickCheck,
    required this.selected,
    required this.accent,
    required this.textAccent,
    required this.onTap,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final answered = selected != null;
    final isCorrect = answered && selected == quickCheck.correctIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Question ${index + 1} of $total',
              style: TextStyle(
                color: textAccent,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Row(
              children: List.generate(
                total,
                (i) => Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= index
                          ? accent
                          : accent.withAlpha(40),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SelectionArea(
          child: GptMarkdown(
            sanitizeCoachCurrency(quickCheck.question),
            useDollarSignsForLatex: true,
            html: false,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(
          quickCheck.choices.length,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _QuizChoiceTile(
              index: i,
              letter: _letters[i],
              label: quickCheck.choices[i],
              isCorrect: i == quickCheck.correctIndex,
              isSelected: selected == i,
              locked: answered,
              accent: accent,
              onTap: answered ? null : () => onTap(i),
            ),
          ),
        ),
        if (answered) ...[
          const SizedBox(height: 4),
          isCorrect
              ? _ExplanationBanner(explanation: quickCheck.explanation)
              : _WrongAnswerBanner(explanation: quickCheck.explanation),
          const SizedBox(height: 14),
          ChunkyButton(
            label: index < total - 1 ? 'Next question' : 'See results',
            color: accent,
            icon: Icons.arrow_forward_rounded,
            onPressed: onNext,
          ),
        ],
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  final int correctCount;
  final int total;
  final int xpEarned;

  const _ResultTile({
    required this.correctCount,
    required this.total,
    required this.xpEarned,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.emoji_events_rounded, size: 22, color: AppColors.gold),
            const SizedBox(width: 10),
            Text(
              'You got $correctCount of $total',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        if (xpEarned > 0) ...[
          const SizedBox(height: 8),
          _XpChip(text: '+$xpEarned XP earned'),
        ],
      ],
    );
  }
}

class _ExplanationBanner extends StatelessWidget {
  final String explanation;
  const _ExplanationBanner({required this.explanation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.emerald.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, size: 16, color: AppColors.emerald),
          const SizedBox(width: 8),
          Expanded(
            child: SelectionArea(
              child: GptMarkdown(
                sanitizeCoachCurrency(explanation),
                useDollarSignsForLatex: true,
                html: false,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WrongAnswerBanner extends StatelessWidget {
  final String explanation;
  const _WrongAnswerBanner({required this.explanation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.rose.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cancel_rounded, size: 16, color: AppColors.rose),
          const SizedBox(width: 8),
          Expanded(
            child: SelectionArea(
              child: GptMarkdown(
                sanitizeCoachCurrency(explanation),
                useDollarSignsForLatex: true,
                html: false,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizChoiceTile extends StatelessWidget {
  final int index;
  final String letter;
  final String label;
  final bool isCorrect;
  final bool isSelected;
  final bool locked;
  final Color accent;
  final VoidCallback? onTap;

  const _QuizChoiceTile({
    required this.index,
    required this.letter,
    required this.label,
    required this.isCorrect,
    required this.isSelected,
    required this.locked,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final letterTint = _letterTints[index % _letterTints.length];
    Color borderColor = AppColors.border;
    Color fillColor = AppColors.surfaceElevated;
    // Neutral (not yet answered) state: a soft per-letter tint instead of
    // uniform grey, so A to D read as distinct options at a glance. The
    // letter itself stays a fixed, readable colour regardless of which
    // tint sits behind it.
    Color badgeColor = letterTint.withAlpha(46);
    Color badgeTextColor = AppColors.textPrimary;
    IconData? trailingIcon;
    Color? trailingColor;

    if (locked && isCorrect) {
      borderColor = AppColors.emerald.withAlpha(160);
      fillColor = AppColors.emerald.withAlpha(20);
      badgeColor = AppColors.emerald;
      badgeTextColor = Colors.white;
      trailingIcon = Icons.check_circle_rounded;
      trailingColor = AppColors.emerald;
    } else if (locked && isSelected) {
      borderColor = AppColors.rose.withAlpha(160);
      fillColor = AppColors.rose.withAlpha(20);
      badgeColor = AppColors.rose;
      badgeTextColor = Colors.white;
      trailingIcon = Icons.cancel_rounded;
      trailingColor = AppColors.rose;
    }

    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  letter,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                // Deliberately not wrapped in SelectionArea: nesting one
                // inside this row's own GestureDetector lets the
                // selection gesture recognizer win the arena and swallow
                // the tap, so choices would stop being tappable.
                child: GptMarkdown(
                  sanitizeCoachCurrency(label),
                  useDollarSignsForLatex: true,
                  html: false,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 16, color: trailingColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
