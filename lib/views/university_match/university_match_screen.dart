import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../data/universities_data.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/university_match_service.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/university_picker.dart';
import '../dashboard/dashboard_screen.dart' show openSettingsSheet;

Future<void> _launchUniversityUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// ─── Admissions page button ─────────────────────────────────────────────────

class _VisitAdmissionsButton extends StatelessWidget {
  final String url;
  const _VisitAdmissionsButton({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => _launchUniversityUrl(url),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withAlpha(80)),
          ),
          alignment: Alignment.center,
          child: Text(
            'Visit Official Admissions Page →',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class UniversityMatchScreen extends ConsumerStatefulWidget {
  const UniversityMatchScreen({super.key});

  @override
  ConsumerState<UniversityMatchScreen> createState() =>
      _UniversityMatchScreenState();
}

class _UniversityMatchScreenState extends ConsumerState<UniversityMatchScreen> {
  final _searchCtrl = TextEditingController();
  bool _isGenerating = false;
  String? _error;
  final List<String> _customUniversities = [];

  @override
  void initState() {
    super.initState();
    // Restore custom universities from the cached report (runs after first frame).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cached = ref.read(universityMatchProvider).valueOrNull;
      if (cached != null && cached.customUniversities.isNotEmpty) {
        setState(() {
          for (final u in cached.customUniversities) {
            if (!_customUniversities.contains(u)) _customUniversities.add(u);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _allUniversities => [
    ...UniversityMatchService.kDefaultUniversities,
    ..._customUniversities,
  ];

  // ─── Target university section ─────────────────────────────────────────────

  Widget _buildTargetSection(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final target = findUniversityByName(profile?.targetUniversity);

    if (target == null) {
      return _NoTargetBanner(onOpenSettings: () => openSettingsSheet(context));
    }

    final similar = kUniversities
        .where(
          (u) =>
              u.name != target.name &&
              (u.region == target.region || u.tier == target.tier),
        )
        .take(4)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TargetUniversityCard(entry: target),
        if (similar.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'SIMILAR UNIVERSITIES',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          ...similar.map(
            (u) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SimilarUniversityTile(entry: u),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Divider(color: AppColors.border),
        const SizedBox(height: 20),
      ],
    );
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  Future<void> _generate() async {
    final uid = ref.read(currentUidProvider) ?? '';
    if (uid.isEmpty) return;

    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final profile =
          ref.read(profileProvider).valueOrNull ?? UserProfile.defaults;
      final subjects = ref.read(subjectsProvider).valueOrNull ?? [];
      final achievements = ref.read(achievementsProvider).valueOrNull ?? [];
      final leadership = ref.read(leadershipProvider).valueOrNull ?? [];
      final competitions = ref.read(myCompetitionsProvider).valueOrNull ?? [];
      final lorTokens = ref.read(lorTokensProvider).valueOrNull ?? [];

      final report = await ref
          .read(universityMatchServiceProvider)
          .runAnalysis(
            universities: _allUniversities,
            profile: profile,
            subjects: subjects,
            achievements: achievements,
            leadership: leadership,
            competitions: competitions,
            lorTokens: lorTokens,
            customUniversities: _customUniversities,
          );

      await ref.read(firestoreServiceProvider).saveUniversityMatch(uid, report);

      if (mounted) setState(() => _isGenerating = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _error = 'Analysis failed. Check your connection and try again.';
        });
      }
    }
  }

  void _addUniversity() {
    final name = _searchCtrl.text.trim();
    if (name.isEmpty) return;
    if (_allUniversities.any((u) => u.toLowerCase() == name.toLowerCase())) {
      _searchCtrl.clear();
      return;
    }
    setState(() {
      _customUniversities.add(name);
      _searchCtrl.clear();
    });
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cached = ref.watch(universityMatchProvider).valueOrNull;
    final subjects = ref.watch(subjectsProvider).valueOrNull ?? [];
    final achievements = ref.watch(achievementsProvider).valueOrNull ?? [];
    final competitions = ref.watch(myCompetitionsProvider).valueOrNull ?? [];
    final hasData =
        subjects.isNotEmpty ||
        achievements.isNotEmpty ||
        competitions.isNotEmpty;

    Widget body;
    if (_isGenerating) {
      body = _buildLoading();
    } else if (_error != null && cached == null) {
      body = _buildError();
    } else if (cached != null) {
      body = _buildResults(context, cached);
    } else if (hasData) {
      body = _buildGeneratePrompt(context);
    } else {
      body = _buildEmptyState(context);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(cached),
      body: body,
    );
  }

  PreferredSizeWidget _buildAppBar(UniversityMatchReport? cached) {
    return AppBar(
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
                colors: [AppColors.teal, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 15,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'University Match',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      actions: [
        if (cached != null && !_isGenerating)
          TextButton.icon(
            onPressed: _generate,
            icon: Icon(
              Icons.refresh_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            label: Text(
              'Refresh',
              style: TextStyle(color: AppColors.primary, fontSize: 13),
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  // ─── Loading ─────────────────────────────────────────────────────────────

  Widget _buildLoading() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2.5,
            ),
            const SizedBox(height: 28),
            Text(
              'Analysing ${_allUniversities.length} universities…',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This may take 30–45 seconds',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Error ────────────────────────────────────────────────────────────────

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.rose, size: 48),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _generate,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTargetSection(context),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      color: AppColors.textMuted,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Build your profile first',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Add your subjects, achievements and competitions to see your university match scores.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Go to Vault'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Generate prompt (no cache yet, but has data) ─────────────────────────

  Widget _buildGeneratePrompt(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          SizedBox(width: double.infinity, child: _buildTargetSection(context)),
          const SizedBox(height: 16),
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(80)),
            ),
            child: Icon(
              Icons.school_rounded,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'University Match',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Discover which universities your profile fits best, with specific strengths and gaps for each.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          _AddUniversityField(controller: _searchCtrl, onAdd: _addUniversity),
          const SizedBox(height: 20),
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
              onPressed: _generate,
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text(
                'Analyse My Matches',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Preview list of universities
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Universities that will be analysed',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 10),
                ..._allUniversities.map(
                  (u) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_outlined,
                          color: AppColors.textMuted,
                          size: 14,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          u,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ─── Results view ─────────────────────────────────────────────────────────

  Widget _buildResults(BuildContext context, UniversityMatchReport report) {
    final best = report.results.isEmpty ? null : report.results.first;
    final d = DateTime.now().difference(report.generatedAt).inDays;
    final ageText = d == 0
        ? 'Today'
        : d == 1
        ? '1 day ago'
        : '$d days ago';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        _buildTargetSection(context),

        // Best match banner
        if (best != null) ...[
          _BestMatchBanner(result: best),
          const SizedBox(height: 16),
        ],

        // Add university field
        _AddUniversityField(controller: _searchCtrl, onAdd: _addUniversity),
        const SizedBox(height: 12),

        // Last updated bar
        Row(
          children: [
            Icon(Icons.schedule_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 5),
            Text(
              'Last updated $ageText',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const Spacer(),
            ClickableCursor(
              child: GestureDetector(
                onTap: _generate,
                child: Text(
                  'Refresh',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // University cards
        ...report.results.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _UniversityCard(result: r),
          ),
        ),
      ],
    );
  }
}

// ─── Target university card ────────────────────────────────────────────────────

class _TargetUniversityCard extends StatefulWidget {
  final UniversityEntry entry;
  const _TargetUniversityCard({required this.entry});

  @override
  State<_TargetUniversityCard> createState() => _TargetUniversityCardState();
}

class _TargetUniversityCardState extends State<_TargetUniversityCard> {
  bool _expanded = true;

  Color get _tierColor => switch (widget.entry.tier) {
    'elite' => AppColors.amber,
    'strong' => AppColors.teal,
    _ => AppColors.emerald,
  };

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primaryGlow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primary.withAlpha(120),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flag_rounded, size: 11, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'YOUR TARGET',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _tierColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _tierColor.withAlpha(80)),
                    ),
                    child: Text(
                      e.tier.toUpperCase(),
                      style: TextStyle(
                        color: _tierColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                e.name,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                e.country,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              _VisitAdmissionsButton(url: e.url),
              if (_expanded) ...[
                if (e.tags.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: e.tags
                        .map(
                          (t) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'ACADEMIC REQUIREMENTS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                _ReqRow(label: 'A-Level', value: e.aLevelReq),
                _ReqRow(label: 'IB', value: e.ibReq),
                if (e.qceNote.isNotEmpty)
                  _ReqRow(label: 'QCE', value: e.qceNote),
                if (e.satNote.isNotEmpty)
                  _ReqRow(label: 'SAT', value: e.satNote),
                if (e.admissionsTest != null)
                  _ReqRow(label: 'Admissions test', value: e.admissionsTest!),
                _ReqRow(
                  label: 'Application deadline',
                  value: e.applicationDeadline,
                ),
                const SizedBox(height: 14),
                Text(
                  'KEY FACTS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                for (final fact in e.keyFacts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(
                            Icons.circle,
                            size: 4,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fact,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const UniversityDisclaimer(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReqRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReqRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Similar university tile ───────────────────────────────────────────────────

class _SimilarUniversityTile extends StatelessWidget {
  final UniversityEntry entry;
  const _SimilarUniversityTile({required this.entry});

  Color get _tierColor => switch (entry.tier) {
    'elite' => AppColors.amber,
    'strong' => AppColors.teal,
    _ => AppColors.emerald,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.country,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _tierColor.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _tierColor.withAlpha(80)),
            ),
            child: Text(
              entry.tier.toUpperCase(),
              style: TextStyle(
                color: _tierColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _launchUniversityUrl(entry.url),
            child: Icon(
              Icons.open_in_new_rounded,
              size: 15,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── No target banner ──────────────────────────────────────────────────────────

class _NoTargetBanner extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const _NoTargetBanner({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.flag_outlined, color: AppColors.textMuted, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set your target university in Settings to see personalised guidance',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                ClickableCursor(
                  child: GestureDetector(
                    onTap: onOpenSettings,
                    child: Text(
                      'Open Settings →',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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

// ─── Best match banner ────────────────────────────────────────────────────────

class _BestMatchBanner extends StatelessWidget {
  final UniversityMatchResult result;
  const _BestMatchBanner({required this.result});

  @override
  Widget build(BuildContext context) {
    final col = _scoreColor(result.readinessScore);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: col.withAlpha(14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: col.withAlpha(80)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: col.withAlpha(25),
              shape: BoxShape.circle,
              border: Border.all(color: col.withAlpha(80)),
            ),
            child: Icon(Icons.emoji_events_rounded, color: col, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR BEST MATCH',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  result.universityName,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (result.strengths.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      result.strengths.first,
                      style: TextStyle(color: col, fontSize: 12, height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${result.readinessScore}',
                style: TextStyle(
                  color: col,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
              Text(
                '/100',
                style: TextStyle(
                  color: col.withAlpha(160),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Add university field ─────────────────────────────────────────────────────

class _AddUniversityField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onAdd;
  const _AddUniversityField({required this.controller, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            onSubmitted: (_) => onAdd(),
            decoration: InputDecoration(
              hintText: 'Add another university…',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
              filled: true,
              fillColor: AppColors.surfaceElevated,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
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
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: onAdd,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          child: const Text(
            'Add',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// ─── University card ──────────────────────────────────────────────────────────

class _UniversityCard extends StatefulWidget {
  final UniversityMatchResult result;
  const _UniversityCard({required this.result});

  @override
  State<_UniversityCard> createState() => _UniversityCardState();
}

class _UniversityCardState extends State<_UniversityCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final col = _scoreColor(r.readinessScore);
    final entry = findUniversityByName(r.universityName);

    return ClickableCursor(
      child: GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _expanded ? col.withAlpha(80) : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      r.universityName,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Text(
                        '${r.readinessScore}',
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
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                      size: 22,
                    ),
                  ),
                ],
              ),

              if (entry != null) ...[
                const SizedBox(height: 10),
                _VisitAdmissionsButton(url: entry.url),
              ],

              // ── Score bar ─────────────────────────────────────────────
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: r.readinessScore / 100,
                  minHeight: 4,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(col),
                ),
              ),

              // ── Collapsed: 2 strengths + 2 gaps as tags ───────────────
              if (!_expanded) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...r.strengths
                        .take(2)
                        .map((s) => _MatchTag(s, isStrength: true)),
                    ...r.gaps
                        .take(2)
                        .map((g) => _MatchTag(g, isStrength: false)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 13,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        r.nextStep,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // ── Expanded: full detail ─────────────────────────────────
              if (_expanded) ...[
                const SizedBox(height: 16),
                _DetailSection(
                  label: 'Strengths',
                  items: r.strengths,
                  isStrength: true,
                ),
                const SizedBox(height: 12),
                _DetailSection(label: 'Gaps', items: r.gaps, isStrength: false),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withAlpha(60)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RECOMMENDED NEXT STEP',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        r.nextStep,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Detail section (inside expanded card) ────────────────────────────────────

class _DetailSection extends StatelessWidget {
  final String label;
  final List<String> items;
  final bool isStrength;
  const _DetailSection({
    required this.label,
    required this.items,
    required this.isStrength,
  });

  @override
  Widget build(BuildContext context) {
    final col = isStrength ? AppColors.emerald : AppColors.rose;
    final icon = isStrength ? Icons.check_circle_rounded : Icons.cancel_rounded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: col,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, color: col, size: 13),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Match tag chip ───────────────────────────────────────────────────────────

class _MatchTag extends StatelessWidget {
  final String text;
  final bool isStrength;
  const _MatchTag(this.text, {required this.isStrength});

  @override
  Widget build(BuildContext context) {
    final col = isStrength ? AppColors.emerald : AppColors.rose;
    final icon = isStrength ? Icons.check_rounded : Icons.close_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: col.withAlpha(18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: col.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: col, size: 11),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: col,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper ───────────────────────────────────────────────────────────────────

Color _scoreColor(int score) {
  if (score >= 80) return AppColors.emerald;
  if (score >= 60) return AppColors.amber;
  return AppColors.rose;
}
