import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/firestore_service.dart';
import '../../utils/usage_limits.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/waitlist_dialog.dart';

// ─── State enum ───────────────────────────────────────────────────────────────

enum _Phase { idle, scanning, result }

// ─── Screen ───────────────────────────────────────────────────────────────────

class AppShieldScreen extends ConsumerStatefulWidget {
  const AppShieldScreen({super.key});

  @override
  ConsumerState<AppShieldScreen> createState() => _AppShieldScreenState();
}

class _AppShieldScreenState extends ConsumerState<AppShieldScreen> {
  final _targetCtrl = TextEditingController();
  _Phase _phase = _Phase.idle;
  ShieldAnalysis? _result;
  String? _fieldError;
  String? _runError;

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  // Whether the user is currently out of free Shield scans this month,
  // re-derived at call time so a double tap right as the gate flips cannot
  // slip a scan through.
  bool _isGatedNow() {
    final isPaid = ref.read(entitlementPlanProvider).valueOrNull == 'strategic';
    if (isPaid) return false;
    final limit = resolveFeatureLimit(
      'shield',
      ref.read(limitsConfigProvider).valueOrNull,
    );
    final used = ref.read(shieldUsageCountProvider).valueOrNull ?? 0;
    return remainingSessions(limit: limit, used: used) <= 0;
  }

  Future<void> _run() async {
    if (_phase != _Phase.idle) return; // guard double taps

    final target = _targetCtrl.text.trim();
    if (target.isEmpty) {
      setState(() => _fieldError = 'Enter a university and program');
      return;
    }

    if (_isGatedNow()) return; // checked again, in case of a stale rebuild

    setState(() {
      _phase = _Phase.scanning;
      _fieldError = null;
      _runError = null;
    });

    try {
      final uid = ref.read(currentUidProvider) ?? '';
      final profile =
          ref.read(profileProvider).valueOrNull ?? UserProfile.defaults;
      final subjects = ref.read(subjectsProvider).valueOrNull ?? [];
      final achievements = ref.read(achievementsProvider).valueOrNull ?? [];
      final leadership = ref.read(leadershipProvider).valueOrNull ?? [];
      final competitions = ref.read(myCompetitionsProvider).valueOrNull ?? [];
      final lorTokens = ref.read(lorTokensProvider).valueOrNull ?? [];

      final analysis = await ref
          .read(shieldServiceProvider)
          .runAnalysis(
            target: target,
            profile: profile,
            subjects: subjects,
            achievements: achievements,
            leadership: leadership,
            competitions: competitions,
            lorTokens: lorTokens,
          );

      if (uid.isNotEmpty) {
        final fs = ref.read(firestoreServiceProvider);
        await fs.saveShieldAnalysis(uid, analysis);
        // Increment the monthly scan counter only after a successful,
        // already-saved result, so a failed analysis never costs a scan.
        try {
          await fs.incrementUsage(uid, 'shield');
        } catch (e) {
          FirestoreService.logError('incrementUsage(shield)', e);
        }
      }

      if (mounted) {
        setState(() {
          _result = analysis;
          _phase = _Phase.result;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _phase = _Phase.idle;
          _runError = 'Analysis failed. Check your connection and try again.';
        });
      }
    }
  }

  void _viewPast(ShieldAnalysis a) => setState(() {
    _result = a;
    _phase = _Phase.result;
  });

  void _rerun(ShieldAnalysis a) {
    _targetCtrl.text = a.programName.isNotEmpty
        ? '${a.universityName} - ${a.programName}'
        : a.universityName;
    _run();
  }

  void _newAudit() => setState(() {
    _phase = _Phase.idle;
    _result = null;
  });

  void _showFix(ShieldChecklistItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          20,
          24,
          MediaQuery.of(context).viewInsets.bottom + 40,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _statusIcon(item.status),
                  color: _statusColor(item.status),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.category.toUpperCase(),
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              item.detail,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.65,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withAlpha(80)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RECOMMENDED ACTION',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.actionPrompt,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPremiumDialog() =>
      showWaitlistDialog(context, featureName: 'App Shield Deep Scan');

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isPaid =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
    final limit = resolveFeatureLimit(
      'shield',
      ref.watch(limitsConfigProvider).valueOrNull,
    );
    final used = ref.watch(shieldUsageCountProvider).valueOrNull ?? 0;
    final remaining = remainingSessions(limit: limit, used: used);
    final isGated = !isPaid && remaining <= 0;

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
                  colors: [AppColors.primary, AppColors.violet],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'App-Shield Audit',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: _phase == _Phase.result
            ? [
                TextButton.icon(
                  onPressed: _newAudit,
                  icon: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    'New Audit',
                    style: TextStyle(color: AppColors.primary, fontSize: 13),
                  ),
                ),
              ]
            : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: switch (_phase) {
        _Phase.idle => _IdleBody(
          controller: _targetCtrl,
          fieldError: _fieldError,
          runError: _runError,
          onRun: _run,
          onViewPast: _viewPast,
          onRerun: _rerun,
          analysesAsync: ref.watch(shieldAnalysesProvider),
          isGated: isGated,
          isPaid: isPaid,
          remaining: remaining,
          limit: limit,
        ),
        _Phase.scanning => const _ScanView(),
        _Phase.result => _ResultView(
          analysis: _result!,
          onFix: _showFix,
          onPremium: _showPremiumDialog,
        ),
      },
    );
  }
}

// ─── Idle body ────────────────────────────────────────────────────────────────

class _IdleBody extends StatelessWidget {
  final TextEditingController controller;
  final String? fieldError;
  final String? runError;
  final VoidCallback onRun;
  final ValueChanged<ShieldAnalysis> onViewPast;
  final ValueChanged<ShieldAnalysis> onRerun;
  final AsyncValue<List<ShieldAnalysis>> analysesAsync;
  final bool isGated;
  final bool isPaid;
  final int remaining;
  final int limit;

  const _IdleBody({
    required this.controller,
    required this.fieldError,
    required this.runError,
    required this.onRun,
    required this.onViewPast,
    required this.onRerun,
    required this.analysesAsync,
    required this.isGated,
    required this.isPaid,
    required this.remaining,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final past = analysesAsync.valueOrNull ?? [];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Input card ───────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withAlpha(50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.violet],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Target Application',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Enter the university and program you\'re applying to',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (isGated)
                  const _ShieldLimitGate()
                else ...[
                  if (!isPaid) ...[
                    Text(
                      '$remaining of $limit scans left this month.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: controller,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    onSubmitted: (_) => onRun(),
                    decoration: InputDecoration(
                      hintText: 'e.g. Stanford University - Computer Science',
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      errorText: fieldError,
                      prefixIcon: Icon(
                        Icons.school_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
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
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.rose),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.rose,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: onRun,
                      icon: const Icon(Icons.radar_rounded, size: 18),
                      label: const Text(
                        'Run Shield Analysis',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (runError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rose.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.rose.withAlpha(80),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 15,
                            color: AppColors.rose,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              runError!,
                              style: TextStyle(
                                color: AppColors.rose,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),

          // ── Past audits ──────────────────────────────────────────
          if (past.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              'Past Audits',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 12),
            ...past
                .take(5)
                .map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PastAuditCard(
                      analysis: a,
                      onView: () => onViewPast(a),
                      onRerun: () => onRerun(a),
                    ),
                  ),
                ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─── Shield limit gate (free tier monthly scan limit) ───────────────────────

class _ShieldLimitGate extends StatelessWidget {
  const _ShieldLimitGate();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withAlpha(80)),
      ),
      child: Column(
        children: [
          Icon(Icons.lock_rounded, color: AppColors.gold, size: 22),
          const SizedBox(height: 12),
          Text(
            "You've used your free scan for this month.",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'A Strategic plan with unlimited scans and a deep scan is planned '
            'and currently waitlist only.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ClickableCursor(
            child: GestureDetector(
              onTap: () => showWaitlistDialog(
                context,
                featureName: 'Unlimited App Shield Scans',
              ),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gold, AppColors.amber],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Join the Strategic waitlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Past audit card ──────────────────────────────────────────────────────────

class _PastAuditCard extends StatelessWidget {
  final ShieldAnalysis analysis;
  final VoidCallback onView;
  final VoidCallback onRerun;

  const _PastAuditCard({
    required this.analysis,
    required this.onView,
    required this.onRerun,
  });

  @override
  Widget build(BuildContext context) {
    final col = _statusColor(analysis.overallStatus);
    return ClickableCursor(
      child: GestureDetector(
        onTap: onView,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: col.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: col.withAlpha(80)),
                ),
                child: Text(
                  analysis.overallStatus,
                  style: TextStyle(
                    color: col,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysis.universityName,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (analysis.programName.isNotEmpty)
                      Text(
                        analysis.programName,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                tooltip: 'Re-run analysis',
                onPressed: onRerun,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Scan animation ───────────────────────────────────────────────────────────

const _kScanPhases = [
  'Scanning academic profile',
  'Analysing competition portfolio',
  'Checking letters of recommendation',
  'Auditing narrative coherency',
  'Compiling audit report',
];

class _ScanView extends StatefulWidget {
  const _ScanView();

  @override
  State<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<_ScanView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _glow;
  int _phaseIdx = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);
    _scale = Tween(
      begin: 0.93,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _glow = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (mounted) {
        setState(() => _phaseIdx = (_phaseIdx + 1) % _kScanPhases.length);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing shield with glow rings
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, child) => Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withAlpha(
                        (_glow.value * 35).toInt(),
                      ),
                    ),
                  ),
                  // Mid glow
                  Container(
                    width: 136,
                    height: 136,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withAlpha(
                        (_glow.value * 45).toInt(),
                      ),
                    ),
                  ),
                  // Shield
                  Transform.scale(
                    scale: _scale.value,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withAlpha(
                            (80 + _glow.value * 175).toInt(),
                          ),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(
                              (_glow.value * 110).toInt(),
                            ),
                            blurRadius: 28,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.shield_rounded,
                        color: AppColors.primary,
                        size: 42,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Phase progress dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _kScanPhases.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  width: i == _phaseIdx ? 28 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i < _phaseIdx
                        ? AppColors.primary.withAlpha(110)
                        : i == _phaseIdx
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: Text(
                _kScanPhases[_phaseIdx],
                key: ValueKey(_phaseIdx),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'This may take 20–30 seconds',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Result view ──────────────────────────────────────────────────────────────

class _ResultView extends StatelessWidget {
  final ShieldAnalysis analysis;
  final ValueChanged<ShieldChecklistItem> onFix;
  final VoidCallback onPremium;

  const _ResultView({
    required this.analysis,
    required this.onFix,
    required this.onPremium,
  });

  @override
  Widget build(BuildContext context) {
    final statusCol = _statusColor(analysis.overallStatus);
    final coherencyCol = _coherencyColor(analysis.narrativeCoherencyScore);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Status header ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: statusCol.withAlpha(70)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        analysis.universityName,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (analysis.programName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          analysis.programName,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: statusCol.withAlpha(22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusCol.withAlpha(100)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _overallIcon(analysis.overallStatus),
                        color: statusCol,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        analysis.overallStatus,
                        style: TextStyle(
                          color: statusCol,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Checklist ────────────────────────────────────────────────
          _label('Checklist'),
          const SizedBox(height: 10),
          ...analysis.checklist.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ChecklistTile(item: item, onFix: () => onFix(item)),
            ),
          ),

          const SizedBox(height: 20),

          // ── Narrative coherency ──────────────────────────────────────
          _label('Narrative Coherency'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Coherency Score',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${analysis.narrativeCoherencyScore}/100',
                      style: TextStyle(
                        color: coherencyCol,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: analysis.narrativeCoherencyScore / 100,
                    minHeight: 8,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(coherencyCol),
                  ),
                ),
                if (analysis.narrativeGap != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.gold,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          analysis.narrativeGap!,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Top priority action ──────────────────────────────────────
          _label('Top Priority Action'),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withAlpha(80)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(40),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.priority_high_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DO THIS FIRST',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        analysis.topPriorityAction,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.65,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ── Premium gate ─────────────────────────────────────────────
          _PremiumGate(onUpgrade: onPremium),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  static Widget _label(String text) => Text(
    text,
    style: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
    ),
  );
}

// ─── Checklist tile ───────────────────────────────────────────────────────────

class _ChecklistTile extends StatelessWidget {
  final ShieldChecklistItem item;
  final VoidCallback onFix;

  const _ChecklistTile({required this.item, required this.onFix});

  @override
  Widget build(BuildContext context) {
    final col = _statusColor(item.status);
    final needsFix = item.status != 'VERIFIED';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: needsFix ? col.withAlpha(55) : AppColors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(_statusIcon(item.status), color: col, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.category.toUpperCase(),
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                if (needsFix) ...[
                  const SizedBox(height: 10),
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: onFix,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Fix This',
                            style: TextStyle(
                              color: col,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: col,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Premium gate ─────────────────────────────────────────────────────────────

class _PremiumGate extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _PremiumGate({required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withAlpha(60)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Blurred placeholder content
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEEP ETHICS & COHERENCY SCAN',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                for (final _ in List.generate(4, (_) => 0)) ...[
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 170,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
          // Blur overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Lock content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withAlpha(25),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold.withAlpha(80)),
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    color: AppColors.gold,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Deep Ethics & Coherency Scan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Plagiarism risk, ethical consistency, curriculum-specific formatting audits, and broken portfolio link detection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                ClickableCursor(
                  child: GestureDetector(
                    onTap: onUpgrade,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.gold, AppColors.amber],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Join Priority Waitlist - \$39/month',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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

// ─── Helpers ──────────────────────────────────────────────────────────────────

Color _statusColor(String status) => switch (status) {
  'STRONG' || 'VERIFIED' => AppColors.emerald,
  'CAUTION' || 'WARNING' => AppColors.amber,
  _ => AppColors.rose,
};

IconData _statusIcon(String status) => switch (status) {
  'VERIFIED' => Icons.check_circle_rounded,
  'WARNING' => Icons.warning_rounded,
  _ => Icons.cancel_rounded,
};

IconData _overallIcon(String status) => switch (status) {
  'STRONG' => Icons.verified_rounded,
  'CAUTION' => Icons.warning_amber_rounded,
  _ => Icons.gpp_bad_rounded,
};

Color _coherencyColor(int score) {
  if (score >= 81) return AppColors.emerald;
  if (score >= 61) return AppColors.teal;
  if (score >= 31) return AppColors.amber;
  return AppColors.rose;
}
