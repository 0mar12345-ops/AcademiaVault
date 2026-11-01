import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/achievement_score_calculator.dart';
import '../../services/simulator_service.dart';
import '../../widgets/glass_card.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class ProfileSimulatorScreen extends ConsumerStatefulWidget {
  const ProfileSimulatorScreen({super.key});

  @override
  ConsumerState<ProfileSimulatorScreen> createState() =>
      _ProfileSimulatorScreenState();
}

class _ProfileSimulatorScreenState
    extends ConsumerState<ProfileSimulatorScreen> {
  final Set<String> _selected = {};
  final List<String> _custom = [];
  final TextEditingController _inputCtrl = TextEditingController();
  SimulationResult? _result;
  bool _isSimulating = false;
  String? _error;
  bool _goalsSaved = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  List<String> get _allSelected => _selected.toList() + _custom;

  void _toggleScenario(String s) {
    setState(() {
      if (_selected.contains(s)) {
        _selected.remove(s);
      } else {
        _selected.add(s);
      }
      _result = null;
      _goalsSaved = false;
    });
  }

  void _addCustomScenario() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _custom.add(text);
      _selected.add(text);
      _inputCtrl.clear();
      _result = null;
      _goalsSaved = false;
    });
  }

  Future<void> _simulate(
    AchievementScoreResult currentScore,
    List<Subject> subjects,
    List<Achievement> achievements,
    List<LeadershipRole> leadership,
    List<MyCompetition> competitions,
  ) async {
    final scenarios = _allSelected;
    if (scenarios.isEmpty) return;

    setState(() {
      _isSimulating = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(simulatorServiceProvider)
          .simulate(
            scenarios: scenarios,
            currentScore: currentScore,
            subjects: subjects,
            achievements: achievements,
            leadership: leadership,
            competitions: competitions,
          );
      if (mounted) {
        setState(() {
          _result = result;
          _isSimulating = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSimulating = false;
          _error = 'Simulation failed. Check your connection and try again.';
        });
      }
    }
  }

  Future<void> _saveGoals() async {
    final uid = ref.read(currentUidProvider) ?? '';
    if (uid.isEmpty || _allSelected.isEmpty) return;
    final fs = ref.read(firestoreServiceProvider);
    for (final desc in _allSelected) {
      await fs.addGoal(
        uid,
        SimulatorGoal(description: desc, savedAt: DateTime.now()),
      );
    }
    if (mounted) setState(() => _goalsSaved = true);
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final subjects = ref.watch(subjectsProvider).valueOrNull ?? [];
    final achievements = ref.watch(achievementsProvider).valueOrNull ?? [];
    final leadership = ref.watch(leadershipProvider).valueOrNull ?? [];
    final competitions = ref.watch(myCompetitionsProvider).valueOrNull ?? [];

    final currentScore = AchievementScoreCalculator.calculate(
      profile: profile ?? UserProfile.defaults,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
    );

    final scenarios = SimulatorService.generateScenarios(
      score: currentScore,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.violet, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Profile Simulator',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Current score ──────────────────────────────────────────
            _CurrentScoreCard(result: currentScore),
            const SizedBox(height: 24),

            // ── Scenario selector ─────────────────────────────────────
            _sectionLabel('What if I…'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...scenarios.map(
                  (s) => _ScenarioChip(
                    label: s,
                    selected: _selected.contains(s),
                    onTap: () => _toggleScenario(s),
                  ),
                ),
                ..._custom.map(
                  (s) => _ScenarioChip(
                    label: s,
                    selected: true,
                    onTap: () {
                      setState(() {
                        _custom.remove(s);
                        _selected.remove(s);
                        _result = null;
                      });
                    },
                    isCustom: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Custom scenario input ─────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                    onSubmitted: (_) => _addCustomScenario(),
                    decoration: InputDecoration(
                      hintText: 'Add your own scenario…',
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.edit_rounded,
                        color: AppColors.textMuted,
                        size: 16,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceElevated,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addCustomScenario,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Simulate button ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _allSelected.isEmpty
                      ? AppColors.surfaceBright
                      : AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: (_allSelected.isEmpty || _isSimulating)
                    ? null
                    : () => _simulate(
                        currentScore,
                        subjects,
                        achievements,
                        leadership,
                        competitions,
                      ),
                icon: _isSimulating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.bolt_rounded, size: 18),
                label: Text(
                  _isSimulating
                      ? 'Calculating…'
                      : _allSelected.isEmpty
                      ? 'Select scenarios above'
                      : 'Simulate Impact',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            // ── Error ─────────────────────────────────────────────────
            if (_error != null) ...[
              const SizedBox(height: 12),
              _ErrorBanner(message: _error!),
            ],

            // ── Result ───────────────────────────────────────────────
            if (_result != null) ...[
              const SizedBox(height: 28),
              _SimulationResultCard(result: _result!),
              const SizedBox(height: 16),
              _BuildPlanButton(
                saved: _goalsSaved,
                enabled: !_goalsSaved && _allSelected.isNotEmpty,
                onTap: _saveGoals,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

// ─── Current score card ───────────────────────────────────────────────────────

class _CurrentScoreCard extends StatelessWidget {
  final AchievementScoreResult result;
  const _CurrentScoreCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final col = _scoreCol(result.total);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: col.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircularPercentIndicator(
            radius: 52,
            lineWidth: 8,
            percent: (result.total / 100).clamp(0.0, 1.0),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${result.total}',
                  style: TextStyle(
                    color: col,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
                Text(
                  '/100',
                  style: TextStyle(
                    color: col.withAlpha(160),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            progressColor: col,
            backgroundColor: AppColors.border,
            circularStrokeCap: CircularStrokeCap.round,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENT SCORE',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                _MiniBar('Academics', result.academics, 20),
                _MiniBar('Leadership', result.leadership, 20),
                _MiniBar('Research', result.research, 20),
                _MiniBar('Competitions', result.competitions, 20),
                _MiniBar('Community', result.community, 10),
                _MiniBar('Portfolio', result.portfolio, 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBar extends StatelessWidget {
  final String label;
  final int score, max;
  const _MiniBar(this.label, this.score, this.max);

  @override
  Widget build(BuildContext context) {
    final col = max == 20 ? _scoreCol(score * 5) : _scoreCol(score * 10);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: (score / max).clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(col),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$score/$max',
            style: TextStyle(
              color: col,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Scenario chip ────────────────────────────────────────────────────────────

class _ScenarioChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isCustom;
  final VoidCallback onTap;

  const _ScenarioChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.isCustom = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withAlpha(18)
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.primary : AppColors.textMuted,
                size: 15,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (isCustom) ...[
                const SizedBox(width: 6),
                Icon(Icons.close_rounded, color: AppColors.textMuted, size: 13),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Error banner ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.rose.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.rose.withAlpha(80)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 15, color: AppColors.rose),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Simulation result card ───────────────────────────────────────────────────

class _SimulationResultCard extends StatelessWidget {
  final SimulationResult result;
  const _SimulationResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final isPositive = result.delta > 0;
    final deltaCol = isPositive ? AppColors.emerald : AppColors.textMuted;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPositive
              ? AppColors.emerald.withAlpha(70)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Before / After header ────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            decoration: BoxDecoration(
              color: isPositive
                  ? AppColors.emerald.withAlpha(12)
                  : AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Current
                Column(
                  children: [
                    Text(
                      '${result.currentTotal}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      'CURRENT',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: deltaCol,
                    size: 22,
                  ),
                ),
                // Projected
                Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${result.projectedTotal}',
                          style: TextStyle(
                            color: deltaCol,
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                        if (isPositive)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              color: deltaCol,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                    Text(
                      'PROJECTED',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                // Delta badge
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: deltaCol.withAlpha(22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: deltaCol.withAlpha(80)),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${result.delta} pts',
                    style: TextStyle(
                      color: deltaCol,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Category deltas ──────────────────────────────────────────
          if (result.categoryDeltas.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                children: result.categoryDeltas
                    .map((d) => _CategoryDeltaRow(delta: d))
                    .toList(),
              ),
            ),
          ],

          // ── Combined explanation ─────────────────────────────────────
          if (result.combinedExplanation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Text(
                result.combinedExplanation,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.55,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Category delta row ───────────────────────────────────────────────────────

class _CategoryDeltaRow extends StatelessWidget {
  final SimulationCategoryDelta delta;
  const _CategoryDeltaRow({required this.delta});

  @override
  Widget build(BuildContext context) {
    final max =
        (delta.category == 'Community Impact' ||
            delta.category == 'Portfolio Quality')
        ? 10
        : 20;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 116,
                child: Text(
                  delta.category,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${delta.currentScore}',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 11,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '${delta.projectedScore}',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '+${delta.delta}',
                  style: TextStyle(
                    color: AppColors.emerald,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              // Mini progress bar showing projected score
              SizedBox(
                width: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (delta.projectedScore / max).clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.emerald,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$max',
                style: TextStyle(color: AppColors.textMuted, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            delta.explanation,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Build This Plan button ───────────────────────────────────────────────────

class _BuildPlanButton extends StatelessWidget {
  final bool saved;
  final bool enabled;
  final VoidCallback onTap;
  const _BuildPlanButton({
    required this.saved,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: saved ? AppColors.emerald : AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        onPressed: enabled ? onTap : null,
        icon: Icon(
          saved ? Icons.check_circle_rounded : Icons.flag_rounded,
          size: 18,
        ),
        label: Text(
          saved ? 'Plan Saved to Vault!' : 'Build This Plan',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ─── Helper ───────────────────────────────────────────────────────────────────

Color _scoreCol(int score) {
  if (score >= 75) return AppColors.emerald;
  if (score >= 60) return AppColors.violet;
  if (score >= 45) return AppColors.amber;
  return AppColors.rose;
}
