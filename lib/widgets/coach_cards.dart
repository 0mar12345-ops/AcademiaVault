import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import '../core/theme.dart';
import '../utils/coach_response_parser.dart';
import 'chunky_button.dart';
import 'glass_card.dart';
import 'quick_check_card.dart';

/// Tint colours for the Problem Breakdown cards below. Kept in this one
/// place (reusing existing [AppColors] accents rather than inventing new
/// hex values) so every card's colour choice is defined once, not
/// scattered across widget files:
///   Key idea   -> amber (orange)
///   Steps      -> violet
///   Result     -> emerald (green)
///   Quick check -> teal (aqua), see [QuickCheckCard]
abstract final class CoachCardTints {
  static Color get steps => AppColors.violet;
  static Color get result => AppColors.emerald;

  // The Key idea card uses its own brighter orange rather than the shared
  // AppColors.amber (#D97706, tailwind amber-600): that colour reads as
  // muddy brown once the card's ~16% tint overlay sits on the dark
  // surface. AppColors.amber itself is left untouched since it's used
  // elsewhere in the app. keyIdeaAccent (border + icon circle) is a
  // brighter amber/orange; keyIdeaTitle (the "Key idea" label text) is a
  // darker amber so it still reads clearly against the light tint fill.
  static const Color keyIdeaAccent = Color(0xFFF59E0B);
  static const Color keyIdeaTitle = Color(0xFFB45309);
}

BoxDecoration _tintedCardDecoration(Color accent) => BoxDecoration(
  color: accent.withAlpha(40), // ~16% opacity
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: accent.withAlpha(140), width: 1.5),
);

Widget _cardMarkdown(String text, {TextStyle? style}) => SelectionArea(
  child: GptMarkdown(
    text,
    useDollarSignsForLatex: true,
    html: false,
    style:
        style ??
        TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.65),
  ),
);

Widget _cardHeader(
  IconData icon,
  String label,
  Color accent, {
  Color? titleColor,
}) => Row(
  children: [
    Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(icon, size: 15, color: Colors.white),
    ),
    const SizedBox(width: 10),
    Text(
      label,
      style: TextStyle(
        color: titleColor ?? accent,
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  ],
);

// ─── Key idea card ────────────────────────────────────────────────────────

class KeyIdeaCard extends StatelessWidget {
  final String text;
  const KeyIdeaCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _tintedCardDecoration(CoachCardTints.keyIdeaAccent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.lightbulb_rounded,
            'Key idea',
            CoachCardTints.keyIdeaAccent,
            titleColor: CoachCardTints.keyIdeaTitle,
          ),
          const SizedBox(height: 10),
          _cardMarkdown(text),
        ],
      ),
    );
  }
}

// ─── Steps card ───────────────────────────────────────────────────────────

class StepsCard extends StatefulWidget {
  final List<BreakdownStep> steps;
  final bool initiallyExpanded;
  final VoidCallback? onFullyRevealed;

  const StepsCard({
    super.key,
    required this.steps,
    this.initiallyExpanded = false,
    this.onFullyRevealed,
  });

  @override
  State<StepsCard> createState() => _StepsCardState();
}

class _StepsCardState extends State<StepsCard> {
  late int _revealed = widget.initiallyExpanded
      ? widget.steps.length
      : (widget.steps.isEmpty ? 0 : 1);

  @override
  void initState() {
    super.initState();
    if (_revealed >= widget.steps.length) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onFullyRevealed?.call(),
      );
    }
  }

  void _next() {
    setState(() => _revealed = (_revealed + 1).clamp(0, widget.steps.length));
    if (_revealed >= widget.steps.length) widget.onFullyRevealed?.call();
  }

  void _showAll() {
    setState(() => _revealed = widget.steps.length);
    widget.onFullyRevealed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.steps.length;
    final isDone = _revealed >= total;
    final accent = CoachCardTints.steps;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _tintedCardDecoration(accent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.route_rounded, 'Step $_revealed of $total', accent),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : _revealed / total,
              minHeight: 4,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(accent),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _revealed; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: i == _revealed - 1 && !widget.initiallyExpanded
                  ? _RevealAnimation(
                      key: ValueKey('step-reveal-$i'),
                      child: _StepBody(
                        step: widget.steps[i],
                        number: i + 1,
                        isCurrent: i == _revealed - 1,
                        accent: accent,
                      ),
                    )
                  : _StepBody(
                      step: widget.steps[i],
                      number: i + 1,
                      isCurrent: i == _revealed - 1,
                      accent: accent,
                    ),
            ),
          if (!isDone) ...[
            const SizedBox(height: 4),
            ChunkyButton(label: 'Next step', color: accent, onPressed: _next),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: ClickableCursor(
                child: GestureDetector(
                  onTap: _showAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 4,
                    ),
                    child: Text(
                      'Show all steps',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  final BreakdownStep step;
  final int number;
  final bool isCurrent;
  final Color accent;
  const _StepBody({
    required this.step,
    required this.number,
    required this.isCurrent,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final titleText = step.title.isEmpty ? 'Step $number' : step.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: isCurrent ? accent : accent.withAlpha(90),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isCurrent
                  ? Text(
                      '$number',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titleText,
                style: TextStyle(
                  color: isCurrent
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        // Full card width (not indented under the badge) so a long
        // displayed equation keeps the same available width it would
        // have without the badge, rather than overflowing by the
        // badge's width.
        const SizedBox(height: 6),
        _cardMarkdown(
          step.body,
          style: TextStyle(
            color: isCurrent ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

/// Short fade + rise used the one time a new step is revealed. No new
/// package: [TweenAnimationBuilder] is built into Flutter.
class _RevealAnimation extends StatelessWidget {
  final Widget child;
  const _RevealAnimation({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 8), child: child),
      ),
      child: child,
    );
  }
}

// ─── Result card ──────────────────────────────────────────────────────────

class ResultCard extends StatelessWidget {
  final String text;
  const ResultCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final accent = CoachCardTints.result;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _tintedCardDecoration(accent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 19,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Result',
                style: TextStyle(
                  color: accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _cardMarkdown(text),
        ],
      ),
    );
  }
}

// ─── Summary ──────────────────────────────────────────────────────────────

class SummarySection extends StatelessWidget {
  final String text;
  const SummarySection({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.summarize_rounded, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: _cardMarkdown(
            text,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Composite view ─────────────────────────────────────────────────────

/// Renders a full Problem Breakdown as a sequence of colourful cards, with
/// the Result, Summary and Quick check revealed only once every step has
/// been shown (or "Show all steps" was tapped). History rows pass
/// [isHistory] so everything opens already fully shown.
class ProblemBreakdownView extends StatefulWidget {
  final ProblemBreakdown breakdown;
  final QuickCheckSet? quickCheck;
  final bool isHistory;
  final Set<int> quickCheckAwardedIndexes;
  final Map<int, int> quickCheckAnswers;
  final void Function(int questionIndex, int chosenIndex)? onQuickCheckAnswer;
  final Key? quickCheckKey;

  const ProblemBreakdownView({
    super.key,
    required this.breakdown,
    this.quickCheck,
    this.isHistory = false,
    this.quickCheckAwardedIndexes = const {},
    this.quickCheckAnswers = const {},
    this.onQuickCheckAnswer,
    this.quickCheckKey,
  });

  @override
  State<ProblemBreakdownView> createState() => _ProblemBreakdownViewState();
}

class _ProblemBreakdownViewState extends State<ProblemBreakdownView> {
  late bool _stepsRevealed = widget.isHistory;

  @override
  Widget build(BuildContext context) {
    final b = widget.breakdown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyIdeaCard(text: b.keyIdea),
        const SizedBox(height: 14),
        StepsCard(
          steps: b.steps,
          initiallyExpanded: widget.isHistory,
          onFullyRevealed: () {
            if (!_stepsRevealed) setState(() => _stepsRevealed = true);
          },
        ),
        if (_stepsRevealed) ...[
          const SizedBox(height: 14),
          ResultCard(text: b.result),
          const SizedBox(height: 14),
          SummarySection(text: b.summary),
        ],
        if (_stepsRevealed && widget.quickCheck != null) ...[
          const SizedBox(height: 18),
          QuickCheckCard(
            key: widget.quickCheckKey,
            quickCheckSet: widget.quickCheck!,
            alreadyAwardedIndexes: widget.quickCheckAwardedIndexes,
            initialAnswers: widget.quickCheckAnswers,
            onAnswer: widget.onQuickCheckAnswer,
          ),
        ],
      ],
    );
  }
}
