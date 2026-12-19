import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/waitlist_dialog.dart';

// ─── Scoring algorithm ────────────────────────────────────────────────────────

abstract final class GciCalculator {
  static const _maxSubject = 60;
  static const _maxAchievement = 80;
  static const _maxLeadership = 45;
  static const _maxCompetition = 40;
  static const _maxSessions = 25;
  static const _maxProfile = 20;
  static const _maxRaw =
      _maxSubject +
      _maxAchievement +
      _maxLeadership +
      _maxCompetition +
      _maxSessions +
      _maxProfile; // 270

  static int subjectPoints(List<Subject> subjects) {
    var pts = 0;
    for (final s in subjects) {
      pts += 8 + _gradeBonus(s);
    }
    return pts.clamp(0, _maxSubject);
  }

  static int achievementPoints(List<Achievement> achievements) {
    var pts = 0;
    for (final a in achievements) {
      var base = 20;
      final txt = '${a.title} ${a.description}'.toLowerCase();
      if (_any(txt, ['international', 'national', 'global', 'first', 'gold'])) {
        base += 10;
      }
      pts += base;
    }
    return pts.clamp(0, _maxAchievement);
  }

  static int leadershipPoints(List<LeadershipRole> roles) =>
      (roles.length * 15).clamp(0, _maxLeadership);

  static int competitionPoints(List<MyCompetition> comps) =>
      (comps.length * 10).clamp(0, _maxCompetition);

  static int sessionPoints(List<CoachSession> sessions) =>
      (sessions.length * 5).clamp(0, _maxSessions);

  static int profileBonus(
    UserProfile? profile, {
    required bool hasSubjects,
    required bool hasAchievements,
    required bool hasLeadership,
    required bool hasCompetitions,
  }) {
    if (profile == null) return 0;
    if (profile.name.isNotEmpty &&
        profile.yearLevel.isNotEmpty &&
        profile.interests.isNotEmpty &&
        hasSubjects &&
        hasAchievements &&
        hasLeadership &&
        hasCompetitions) {
      return _maxProfile;
    }
    return 0;
  }

  static int calculate({
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required List<CoachSession> coachSessions,
    required UserProfile? profile,
  }) {
    final raw =
        subjectPoints(subjects) +
        achievementPoints(achievements) +
        leadershipPoints(leadership) +
        competitionPoints(competitions) +
        sessionPoints(coachSessions) +
        profileBonus(
          profile,
          hasSubjects: subjects.isNotEmpty,
          hasAchievements: achievements.isNotEmpty,
          hasLeadership: leadership.isNotEmpty,
          hasCompetitions: competitions.isNotEmpty,
        );
    return ((raw / _maxRaw) * 1000).round().clamp(0, 1000);
  }

  static int _gradeBonus(Subject s) {
    final p = s.percentage * 100;
    if (p >= 95) return 15;
    if (p >= 80) return 12;
    if (p >= 70) return 9;
    if (p >= 60) return 7;
    if (p >= 50) return 4;
    return 0;
  }

  static bool _any(String t, List<String> terms) => terms.any(t.contains);
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

Color _gciColor(int score) {
  if (score >= 800) return AppColors.emerald;
  if (score >= 600) return AppColors.teal;
  if (score >= 400) return AppColors.violet;
  if (score >= 200) return AppColors.amber;
  return AppColors.rose;
}

String _gciLabel(int score) {
  if (score >= 800) return 'Exceptional';
  if (score >= 600) return 'Competitive';
  if (score >= 400) return 'Developing';
  if (score >= 200) return 'Early Stage';
  return 'Getting Started';
}

String? _gapLabel(GciLeaderboardEntry below, GciLeaderboardEntry above) {
  final diffs = [
    (above.achievementCount - below.achievementCount, 'Achievement'),
    (above.leadershipCount - below.leadershipCount, 'Leadership Role'),
    (above.competitionCount - below.competitionCount, 'Competition'),
    (above.subjectCount - below.subjectCount, 'Subject'),
  ];
  final pos = diffs.where((d) => d.$1 > 0).toList()
    ..sort((a, b) => b.$1.compareTo(a.$1));
  if (pos.isEmpty) return null;
  final n = pos.first.$1;
  final cat = pos.first.$2;
  return 'Has $n more $cat${n > 1 ? "s" : ""}';
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class GciScreen extends ConsumerStatefulWidget {
  const GciScreen({super.key});

  @override
  ConsumerState<GciScreen> createState() => _GciScreenState();
}

class _GciScreenState extends ConsumerState<GciScreen> {
  int _filterIndex = 1; // 0=Global, 1=My Year, 2=My Interests
  bool _calculating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculateAndSave());
  }

  Future<void> _calculateAndSave() async {
    if (!mounted) return;
    setState(() => _calculating = true);
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      setState(() => _calculating = false);
      return;
    }

    final subjects = ref.read(subjectsProvider).valueOrNull ?? [];
    final achievements = ref.read(achievementsProvider).valueOrNull ?? [];
    final leadership = ref.read(leadershipProvider).valueOrNull ?? [];
    final competitions = ref.read(myCompetitionsProvider).valueOrNull ?? [];
    final sessions = ref.read(coachSessionsProvider).valueOrNull ?? [];
    final profile = ref.read(profileProvider).valueOrNull;

    final score = GciCalculator.calculate(
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
      coachSessions: sessions,
      profile: profile,
    );

    try {
      await ref
          .read(firestoreServiceProvider)
          .saveGciEntry(
            uid: uid,
            score: score,
            leaderboardName: (profile?.leaderboardOptIn ?? false)
                ? profile?.leaderboardName
                : null,
            schoolYear: profile?.yearLevel ?? '',
            interests: profile?.interests ?? [],
            subjectCount: subjects.length,
            achievementCount: achievements.length,
            leadershipCount: leadership.length,
            competitionCount: competitions.length,
            coachCount: sessions.length,
          );
    } catch (_) {
      /* non-fatal — leaderboard write can fail silently */
    }

    if (mounted) setState(() => _calculating = false);
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUidProvider);
    final subjects = ref.watch(subjectsProvider).valueOrNull ?? [];
    final achievements = ref.watch(achievementsProvider).valueOrNull ?? [];
    final leadership = ref.watch(leadershipProvider).valueOrNull ?? [];
    final competitions = ref.watch(myCompetitionsProvider).valueOrNull ?? [];
    final sessions = ref.watch(coachSessionsProvider).valueOrNull ?? [];
    final profile = ref.watch(profileProvider).valueOrNull;
    final leaderboard = ref.watch(gciLeaderboardProvider).valueOrNull ?? [];

    final score = GciCalculator.calculate(
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
      coachSessions: sessions,
      profile: profile,
    );

    // Build filtered leaderboard
    final filtered = _filterEntries(leaderboard, uid, profile);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _appBar(context),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Score card ────────────────────────────────────────
                    _ScoreCard(
                      score: score,
                      calculating: _calculating,
                      subjectPts: GciCalculator.subjectPoints(subjects),
                      achievementPts: GciCalculator.achievementPoints(
                        achievements,
                      ),
                      leadershipPts: GciCalculator.leadershipPoints(leadership),
                      competitionPts: GciCalculator.competitionPoints(
                        competitions,
                      ),
                      sessionPts: GciCalculator.sessionPoints(sessions),
                      filtered: filtered,
                      myUid: uid,
                    ),
                    const SizedBox(height: 24),

                    // ── Leaderboard ───────────────────────────────────────
                    _LeaderboardSection(
                      allEntries: leaderboard,
                      filtered: filtered,
                      filterIndex: _filterIndex,
                      myUid: uid,
                      onFilter: (i) => setState(() => _filterIndex = i),
                    ),
                    const SizedBox(height: 20),

                    // ── Locked peer deficit panel ─────────────────────────
                    const _PeerDeficitPanel(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<GciLeaderboardEntry> _filterEntries(
    List<GciLeaderboardEntry> all,
    String? uid,
    UserProfile? profile,
  ) {
    List<GciLeaderboardEntry> result;
    switch (_filterIndex) {
      case 1: // My Year Group
        final year = profile?.yearLevel ?? '';
        result = year.isEmpty
            ? all
            : all.where((e) => e.schoolYear == year).toList();
      case 2: // My Interests
        final interests = profile?.interests ?? [];
        result = interests.isEmpty
            ? all
            : all.where((e) => e.interests.any(interests.contains)).toList();
      default: // Global
        result = all;
    }
    return result.take(10).toList();
  }

  Widget _appBar(BuildContext context) => SliverAppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    floating: true,
    snap: true,
    toolbarHeight: 60,
    leading: IconButton(
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textSecondary,
        size: 18,
      ),
      onPressed: () => Navigator.of(context).pop(),
    ),
    flexibleSpace: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Global Competitiveness Index',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'GCI - powered by your Vault data',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ─── Score Card ───────────────────────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  final int score;
  final bool calculating;
  final int subjectPts,
      achievementPts,
      leadershipPts,
      competitionPts,
      sessionPts;
  final List<GciLeaderboardEntry> filtered;
  final String? myUid;

  const _ScoreCard({
    required this.score,
    required this.calculating,
    required this.subjectPts,
    required this.achievementPts,
    required this.leadershipPts,
    required this.competitionPts,
    required this.sessionPts,
    required this.filtered,
    required this.myUid,
  });

  String _percentile() {
    if (filtered.isEmpty) return '';
    final above = filtered.where((e) => e.gciScore > score).length;
    final pct = ((above / filtered.length) * 100).round();
    return pct == 0 ? 'Top 1%' : 'Top $pct%';
  }

  @override
  Widget build(BuildContext context) {
    final color = _gciColor(score);
    final label = _gciLabel(score);
    final pct = _percentile();
    final fraction = score / 1000;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.surfaceElevated, color.withAlpha(20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withAlpha(70)),
                ),
                child: Text(
                  'GCI SCORE',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Spacer(),
              if (calculating)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Score + arc
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircularPercentIndicator(
                radius: 52,
                lineWidth: 7,
                percent: fraction.clamp(0.0, 1.0),
                backgroundColor: AppColors.border,
                progressColor: color,
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 800,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$score',
                      style: TextStyle(
                        color: color,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      '/1000',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (pct.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          pct,
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'in your year group',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Breakdown
          Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 14),
          Text(
            'SCORE BREAKDOWN',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          _BreakdownBar('Academic', subjectPts, 60, AppColors.primary),
          _BreakdownBar('Achievements', achievementPts, 80, AppColors.amber),
          _BreakdownBar('Leadership', leadershipPts, 45, AppColors.teal),
          _BreakdownBar('Competitions', competitionPts, 40, AppColors.violet),
          _BreakdownBar('Coach Sessions', sessionPts, 25, AppColors.emerald),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  final String label;
  final int score, max;
  final Color color;
  const _BreakdownBar(this.label, this.score, this.max, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : (score / max).clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: Text(
              '$score/$max',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Leaderboard Section ─────────────────────────────────────────────────────

class _LeaderboardSection extends StatelessWidget {
  final List<GciLeaderboardEntry> allEntries, filtered;
  final int filterIndex;
  final String? myUid;
  final ValueChanged<int> onFilter;

  const _LeaderboardSection({
    required this.allEntries,
    required this.filtered,
    required this.filterIndex,
    required this.myUid,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter tabs
        _FilterTabs(selected: filterIndex, onSelect: onFilter),
        const SizedBox(height: 10),
        Text(
          'Names shown are chosen by students. Join from Settings.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            alignment: Alignment.center,
            child: Text(
              'No data yet. Check back after more users join.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          )
        else
          Column(
            children: filtered.asMap().entries.map((entry) {
              final rank = entry.key;
              final e = entry.value;
              final above = rank > 0 ? filtered[rank - 1] : null;
              final isMe = myUid != null && e.uid == myUid;
              return _LeaderboardEntry(
                rank: rank + 1,
                entry: e,
                gapLabel: above != null ? _gapLabel(e, above) : null,
                isMe: isMe,
                topScore: filtered.first.gciScore,
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _FilterTabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const _FilterTabs({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const labels = ['Global', 'My Year', 'My Interests'];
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

class _LeaderboardEntry extends StatelessWidget {
  final int rank;
  final GciLeaderboardEntry entry;
  final String? gapLabel;
  final bool isMe;
  final int topScore;

  const _LeaderboardEntry({
    required this.rank,
    required this.entry,
    this.gapLabel,
    required this.isMe,
    required this.topScore,
  });

  @override
  Widget build(BuildContext context) {
    final color = _gciColor(entry.gciScore);
    final barWidth = topScore == 0 ? 0.0 : entry.gciScore / topScore;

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
              // Rank badge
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
              // Name
              Expanded(
                child: Text(
                  isMe ? '${entry.displayName} (You)' : entry.displayName,
                  style: TextStyle(
                    color: isMe ? AppColors.primary : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              // Score
              Text(
                '${entry.gciScore}',
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Score bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: barWidth.clamp(0.0, 1.0),
              minHeight: 3,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                isMe ? AppColors.primary : color,
              ),
            ),
          ),
          if (gapLabel != null && !isMe) ...[
            const SizedBox(height: 5),
            Text(
              gapLabel!,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Peer Deficit Panel (locked) ─────────────────────────────────────────────

class _PeerDeficitPanel extends StatelessWidget {
  const _PeerDeficitPanel();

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
          // ── Blurred content (placeholder data shapes) ─────────────────
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PEER DEFICIT ANALYSIS',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                // Simulated rows
                for (final w in [0.85, 0.62, 0.78, 0.45]) ...[
                  Row(
                    children: [
                      Container(
                        width: 90,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: w,
                            minHeight: 6,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.borderLight,
                            ),
                          ),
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

          // ── Blur overlay ───────────────────────────────────────────────
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent),
            ),
          ),

          // ── Lock content ───────────────────────────────────────────────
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
                  'Peer Deficit Analysis',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'See exactly what the students above you have logged that you haven\'t, subject by subject, achievement by achievement.',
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
                    onTap: () => showWaitlistDialog(
                      context,
                      featureName: 'GCI Peer Deficit Analysis',
                    ),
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
