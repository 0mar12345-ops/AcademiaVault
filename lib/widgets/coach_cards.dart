import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import '../core/theme.dart';
import '../utils/coach_currency_sanitizer.dart';
import '../utils/coach_response_parser.dart';
import '../utils/usage_limits.dart' show FeatureLimitReachedException;
import 'chunky_button.dart';
import 'coach_visuals.dart';
import 'glass_card.dart';
import 'quick_check_card.dart';
import 'waitlist_dialog.dart';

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
    sanitizeCoachCurrency(text),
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

// ─── What I read card ─────────────────────────────────────────────────────

/// Shown above Key idea only when the answer came from a submitted photo
/// (see [ProblemBreakdown.readAs]). Deliberately plain and calm: neutral
/// surface/border/text tokens already used elsewhere, no new accent
/// colour, since this is a quiet confirmation of what was read rather
/// than one of the coloured Key idea / Steps / Result / Quick check
/// sections.
class ReadAsCard extends StatelessWidget {
  final String text;
  const ReadAsCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_camera_rounded,
                size: 15,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                'What I read',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _cardMarkdown(
            text,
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
  final bool stepHelpPaid;
  final int stepHelpRemaining;
  final int stepHelpLimit;
  final VisualSpec? visual;
  final Future<String> Function(String stepTitle, String stepBody)
  onRequestStepHelp;

  const StepsCard({
    super.key,
    required this.steps,
    this.initiallyExpanded = false,
    this.onFullyRevealed,
    required this.stepHelpPaid,
    required this.stepHelpRemaining,
    required this.stepHelpLimit,
    this.visual,
    required this.onRequestStepHelp,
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
                        totalSteps: total,
                        isCurrent: i == _revealed - 1,
                        accent: accent,
                        stepHelpPaid: widget.stepHelpPaid,
                        stepHelpRemaining: widget.stepHelpRemaining,
                        stepHelpLimit: widget.stepHelpLimit,
                        visual: widget.visual,
                        onRequestStepHelp: widget.onRequestStepHelp,
                      ),
                    )
                  : _StepBody(
                      step: widget.steps[i],
                      number: i + 1,
                      totalSteps: total,
                      isCurrent: i == _revealed - 1,
                      accent: accent,
                      stepHelpPaid: widget.stepHelpPaid,
                      stepHelpRemaining: widget.stepHelpRemaining,
                      stepHelpLimit: widget.stepHelpLimit,
                      visual: widget.visual,
                      onRequestStepHelp: widget.onRequestStepHelp,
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
  final int totalSteps;
  final bool isCurrent;
  final Color accent;
  final bool stepHelpPaid;
  final int stepHelpRemaining;
  final int stepHelpLimit;
  final VisualSpec? visual;
  final Future<String> Function(String stepTitle, String stepBody)
  onRequestStepHelp;
  const _StepBody({
    required this.step,
    required this.number,
    required this.totalSteps,
    required this.isCurrent,
    required this.accent,
    required this.stepHelpPaid,
    required this.stepHelpRemaining,
    required this.stepHelpLimit,
    this.visual,
    required this.onRequestStepHelp,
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
              key: const Key('stepTitle'),
              // Through the same math-aware renderer as the step body
              // (not a plain Text), so a title the model wrote with
              // inline math, for example "Subtract $4$ from both sides",
              // renders the "4" as math instead of showing raw dollar
              // signs. No maxLines/overflow limit, so a long title
              // wraps onto as many lines as it needs, same as a plain
              // Text would have.
              child: GptMarkdown(
                titleText,
                useDollarSignsForLatex: true,
                html: false,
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
        if (visualBelongsToStep(visual, number, totalSteps)) ...[
          const SizedBox(height: 10),
          CoachVisualCard(spec: visual!),
        ],
        const SizedBox(height: 10),
        StepHelpBlock(
          stepTitle: titleText,
          stepBody: step.body,
          accent: accent,
          paid: stepHelpPaid,
          remaining: stepHelpRemaining,
          limit: stepHelpLimit,
          onRequest: onRequestStepHelp,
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
  final bool stepHelpPaid;
  final int stepHelpRemaining;
  final int stepHelpLimit;
  final Future<String> Function(String stepTitle, String stepBody)
  onRequestStepHelp;

  const ProblemBreakdownView({
    super.key,
    required this.breakdown,
    this.quickCheck,
    this.isHistory = false,
    this.quickCheckAwardedIndexes = const {},
    this.quickCheckAnswers = const {},
    this.onQuickCheckAnswer,
    this.quickCheckKey,
    required this.stepHelpPaid,
    required this.stepHelpRemaining,
    required this.stepHelpLimit,
    required this.onRequestStepHelp,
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
        if (b.readAs != null) ...[
          ReadAsCard(text: b.readAs!),
          const SizedBox(height: 14),
        ],
        KeyIdeaCard(text: b.keyIdea),
        const SizedBox(height: 14),
        StepsCard(
          steps: b.steps,
          initiallyExpanded: widget.isHistory,
          onFullyRevealed: () {
            if (!_stepsRevealed) setState(() => _stepsRevealed = true);
          },
          stepHelpPaid: widget.stepHelpPaid,
          stepHelpRemaining: widget.stepHelpRemaining,
          stepHelpLimit: widget.stepHelpLimit,
          visual: b.visual,
          onRequestStepHelp: widget.onRequestStepHelp,
        ),
        if (_stepsRevealed) ...[
          const SizedBox(height: 14),
          ResultCard(text: b.result),
          if (visualShowsAfterResult(b.visual, b.steps.length)) ...[
            const SizedBox(height: 14),
            CoachVisualCard(spec: b.visual!),
          ],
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

// ─── "I still don't get it" step help ───────────────────────────────────

enum _StepHelpPhase { idle, loading, result, error, gated }

/// One "I still don't get it" block under a revealed step. Local UI state
/// only (never saved to Firestore, see the class-level note below): idle
/// (a small button, with a muted "N left this month" line when not on a
/// paid plan), loading, a successful re-explanation (shown once and never
/// replaced by the button again, win or lose there is only one attempt per
/// step per answer), a monthly-limit gate message, or a short retry prompt
/// after a failed attempt (which never consumes the one-per-step
/// allowance, since no explanation was actually shown).
///
/// Firestore/Riverpod-free, exactly like [QuickCheckCard]: [onRequest] is
/// the only way this talks to the outside world. The caller is expected to
/// check the `stepHelp` usage limit before calling Gemini and to increment
/// it only after a successful result, throwing [FeatureLimitReachedException]
/// if a fresh check right before the call finds the limit already reached
/// (the [paid]/[remaining] props below only control what renders at build
/// time; this is the guard against a stale rebuild racing a real tap).
///
/// LIMITATION: a shown re-explanation lives only in this widget's State.
/// Reopening a history tile, or reloading the page, mounts a fresh
/// [StepHelpBlock] with no memory of it, so the step shows its "I still
/// don't get it" button again. This is deliberate (nothing new is written
/// to CoachSession for this feature) and is called out in the build report
/// rather than fixed, since persisting it was explicitly out of scope.
class StepHelpBlock extends StatefulWidget {
  final String stepTitle;
  final String stepBody;
  final Color accent;
  final bool paid;
  final int remaining;
  final int limit;
  final Future<String> Function(String stepTitle, String stepBody) onRequest;

  const StepHelpBlock({
    super.key,
    required this.stepTitle,
    required this.stepBody,
    required this.accent,
    required this.paid,
    required this.remaining,
    required this.limit,
    required this.onRequest,
  });

  @override
  State<StepHelpBlock> createState() => _StepHelpBlockState();
}

class _StepHelpBlockState extends State<StepHelpBlock> {
  _StepHelpPhase _phase = _StepHelpPhase.idle;
  String? _explanation;

  Future<void> _tap() async {
    if (_phase == _StepHelpPhase.loading || _phase == _StepHelpPhase.result) {
      return;
    }
    setState(() => _phase = _StepHelpPhase.loading);
    try {
      final text = await widget.onRequest(widget.stepTitle, widget.stepBody);
      if (!mounted) return;
      setState(() {
        _explanation = text;
        _phase = _StepHelpPhase.result;
      });
    } on FeatureLimitReachedException {
      if (!mounted) return;
      setState(() => _phase = _StepHelpPhase.gated);
    } catch (_) {
      if (!mounted) return;
      setState(() => _phase = _StepHelpPhase.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _StepHelpPhase.result && _explanation != null) {
      return _StepHelpResultBox(accent: widget.accent, text: _explanation!);
    }
    if (_phase == _StepHelpPhase.loading) {
      return const _StepHelpLoadingRow();
    }
    if (_phase == _StepHelpPhase.error) {
      return _StepHelpRetryRow(onRetry: _tap);
    }
    if (_phase == _StepHelpPhase.gated ||
        (!widget.paid && widget.remaining <= 0)) {
      return _StepHelpGateBox(limit: widget.limit);
    }
    return _StepHelpIdleRow(
      remaining: widget.paid ? null : widget.remaining,
      onTap: _tap,
    );
  }
}

class _StepHelpIdleRow extends StatelessWidget {
  final int? remaining;
  final VoidCallback onTap;
  const _StepHelpIdleRow({required this.remaining, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = CoachCardTints.steps;
    // Wrap shrink-wraps to its content's width under the loose constraints
    // a Column gives a non-stretched child, so this is left-aligned at its
    // intrinsic width with no extra wrapper needed. Align looks like the
    // safer choice here but is actually the opposite: Align fills the
    // largest size its own constraints allow on any bounded axis (even a
    // loose 0-to-max one) and only shrink-wraps when that axis is
    // unbounded, so wrapping this in Align (the round 6 attempt) silently
    // forced the whole row back to the card's full width.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 4,
      children: [
          ClickableCursor(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: accent.withAlpha(32),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withAlpha(140), width: 1.3),
                ),
                // No `alignment:` here: Container wraps its child in an
                // implicit Align whenever alignment is set, and Align fills
                // the full width of any bounded constraint (even a loose
                // one), not just an unbounded one. Wrap gives each child a
                // loose-but-bounded maxWidth to decide its own wrapping, so
                // an alignment here silently stretched this pill to the
                // card's full width, the same underlying mechanic as the
                // outer Align removed from this widget in the previous
                // round (which turned out not to be the only place it was
                // happening). Row's own mainAxisSize.min already keeps this
                // sized to its content without needing a Container
                // alignment at all.
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.help_outline_rounded, size: 15, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      "I still don't get it",
                      style: TextStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (remaining != null)
            Text(
              '$remaining left this month',
              style: TextStyle(color: AppColors.textMuted, fontSize: 10.5),
            ),
      ],
    );
  }
}

class _StepHelpLoadingRow extends StatelessWidget {
  const _StepHelpLoadingRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 1.8,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Finding another way to explain it...',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class _StepHelpRetryRow extends StatelessWidget {
  final VoidCallback onRetry;
  const _StepHelpRetryRow({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline_rounded, size: 13, color: AppColors.rose),
        const SizedBox(width: 6),
        Text(
          'Could not get another explanation.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(width: 6),
        ClickableCursor(
          child: GestureDetector(
            onTap: onRetry,
            child: Text(
              'Try again',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepHelpResultBox extends StatelessWidget {
  final Color accent;
  final String text;
  const _StepHelpResultBox({required this.accent, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 14, color: accent),
              const SizedBox(width: 6),
              Text(
                'Another way to see it',
                style: TextStyle(
                  color: accent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectionArea(
            child: GptMarkdown(
              sanitizeCoachCurrency(text),
              useDollarSignsForLatex: true,
              html: false,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepHelpGateBox extends StatelessWidget {
  final int limit;
  const _StepHelpGateBox({required this.limit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withAlpha(70)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_rounded, size: 14, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You've used your $limit step explanations this month.",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Strategic is planned and waitlist only.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
                const SizedBox(height: 4),
                ClickableCursor(
                  child: GestureDetector(
                    onTap: () => showWaitlistDialog(
                      context,
                      featureName: 'Unlimited step explanations',
                    ),
                    child: Text(
                      'Join the Strategic waitlist',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
