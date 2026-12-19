import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../dev/demo_seeder.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../providers/auth_provider.dart';
import '../../services/achievement_score_calculator.dart';
import '../../services/firestore_service.dart';
import '../../services/gamification_service.dart';
import '../../services/intelligence_report_service.dart';
import '../../services/lor_service.dart';
import '../../utils/leaderboard_name_validator.dart';
import '../../utils/profile_display.dart';
import '../../utils/usage_limits.dart';
import '../../widgets/cookie_consent.dart';
import '../../widgets/flex_card_sheet.dart';
import '../../widgets/gamification_sync.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/guided_tour.dart';
import '../../widgets/university_picker.dart';
import '../../widgets/waitlist_dialog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final subjectsAsync = ref.watch(subjectsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);
    final leadershipAsync = ref.watch(leadershipProvider);
    final myCompetitionsAsync = ref.watch(myCompetitionsProvider);
    final universityAppsAsync = ref.watch(universityApplicationsProvider);
    final myScholarshipsAsync = ref.watch(myScholarshipsProvider);
    final profileAsync = ref.watch(profileProvider);
    final profile = profileAsync.valueOrNull;
    final profileLoading = profileAsync.isLoading && !profileAsync.hasValue;

    final subjects = subjectsAsync.valueOrNull ?? [];
    final achievements = achievementsAsync.valueOrNull ?? [];
    final leadership = leadershipAsync.valueOrNull ?? [];

    final subjLoading = subjectsAsync.isLoading && !subjectsAsync.hasValue;
    final achvLoading =
        achievementsAsync.isLoading && !achievementsAsync.hasValue;
    final leadLoading = leadershipAsync.isLoading && !leadershipAsync.hasValue;
    final compLoading =
        myCompetitionsAsync.isLoading && !myCompetitionsAsync.hasValue;
    final uniLoading =
        universityAppsAsync.isLoading && !universityAppsAsync.hasValue;
    final scholLoading =
        myScholarshipsAsync.isLoading && !myScholarshipsAsync.hasValue;

    final hasSoonDeadline = [
      ...(myCompetitionsAsync.valueOrNull ?? []).where(
        (c) => !c.isPast && c.daysUntil <= 30,
      ),
      ...(myScholarshipsAsync.valueOrNull ?? []).where(
        (s) => !s.isPast && s.daysUntil <= 30,
      ),
    ].isNotEmpty;

    final avgScore = subjects.isEmpty
        ? null
        : subjects.map((s) => s.score).reduce((a, b) => a + b) /
              subjects.length;

    final displayName = resolveDisplayName(profile: profile, user: user);
    final initials = initialsFor(displayName);

    // Checklist state: show while any category has 0 loaded items.
    final compsHasData = myCompetitionsAsync.valueOrNull?.isNotEmpty ?? false;
    final uniAppsHasData = universityAppsAsync.valueOrNull?.isNotEmpty ?? false;
    final scholsHasData = myScholarshipsAsync.valueOrNull?.isNotEmpty ?? false;
    final subsHasData = subjectsAsync.valueOrNull?.isNotEmpty ?? false;
    final achvsHasData = achievementsAsync.valueOrNull?.isNotEmpty ?? false;
    final leadHasData = leadershipAsync.valueOrNull?.isNotEmpty ?? false;
    final showChecklist =
        !compsHasData ||
        !uniAppsHasData ||
        !scholsHasData ||
        !subsHasData ||
        !achvsHasData ||
        !leadHasData;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _appBar(context, ref, hasSoonDeadline: hasSoonDeadline),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Profile ──────────────────────────────────────────────
                _ProfileHeader(
                  displayName: displayName,
                  initials: initials,
                  email: user?.email ?? '',
                  totalXp: profile?.totalXp ?? 0,
                  isLoading: profileLoading,
                  onShare: profileLoading
                      ? null
                      : () => FlexCardSheet.show(
                          context,
                          profile: profile,
                          displayName: displayName,
                          initials: initials,
                        ),
                ),
                const SizedBox(height: 20),

                // ── Deadline banner ───────────────────────────────────────
                _DeadlineBanner(async: myCompetitionsAsync),

                // ── Quick stats ───────────────────────────────────────────
                KeyedSubtree(
                  key: TourKeys.statsGrid,
                  child: _QuickStatsRow(
                    avgScore: avgScore,
                    subjectCount: subjLoading ? null : subjects.length,
                    awardCount: achvLoading ? null : achievements.length,
                    roleCount: leadLoading ? null : leadership.length,
                    competitionCount: compLoading
                        ? null
                        : (myCompetitionsAsync.valueOrNull?.length ?? 0),
                    universityCount: uniLoading
                        ? null
                        : (universityAppsAsync.valueOrNull?.length ?? 0),
                    scholarshipCount: scholLoading
                        ? null
                        : (myScholarshipsAsync.valueOrNull?.length ?? 0),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Profile checklist (while any category is empty) ───────
                if (showChecklist) ...[
                  _ProfileChecklistCard(
                    competitionsHasData: compsHasData,
                    universityAppsHasData: uniAppsHasData,
                    scholarshipsHasData: scholsHasData,
                    subjectsHasData: subsHasData,
                    achievementsHasData: achvsHasData,
                    leadershipHasData: leadHasData,
                    onAddCompetition: () => _goToMatchmaker(context),
                    onAddUniversityApp: () =>
                        _openUniversityApplicationSheet(context, ref),
                    onAddScholarship: () => context.go('/scholarships'),
                    onAddSubject: () => _openSubjectSheet(context, ref),
                    onAddAchievement: () => _openAchievementSheet(context, ref),
                    onAddLeadership: () => _openLeadershipSheet(context, ref),
                  ),
                  const SizedBox(height: 28),
                ],

                // ── My Competitions ───────────────────────────────────────
                if (!showChecklist || compsHasData) ...[
                  _MyCompetitionsSection(
                    async: myCompetitionsAsync,
                    onDelete: (c) => _deleteMyCompetition(context, ref, c),
                  ),
                  const SizedBox(height: 32),
                ],

                // ── University Applications ───────────────────────────────
                if (!showChecklist || uniAppsHasData) ...[
                  _UniversityApplicationsSection(
                    async: universityAppsAsync,
                    onAdd: () => _openUniversityApplicationSheet(context, ref),
                    onEdit: (a) => _openUniversityApplicationSheet(
                      context,
                      ref,
                      existing: a,
                    ),
                    onDelete: (a) =>
                        _deleteUniversityApplication(context, ref, a),
                  ),
                  const SizedBox(height: 32),
                ],

                // ── My Scholarships ───────────────────────────────────────
                if (!showChecklist || scholsHasData) ...[
                  _MyScholarshipsSection(async: myScholarshipsAsync),
                  const SizedBox(height: 32),
                ],

                // ── Subjects ─────────────────────────────────────────────
                if (!showChecklist || subsHasData) ...[
                  SectionHeader(
                    title: 'Academic Subjects',
                    action: 'Add',
                    onAction: () => _openSubjectSheet(context, ref),
                  ),
                  _AsyncSection(
                    async: subjectsAsync,
                    emptyIcon: Icons.functions_rounded,
                    emptyLabel: 'No subjects yet',
                    emptyAction: 'Add your first subject',
                    onAdd: () => _openSubjectSheet(context, ref),
                    builder: (subjects) => Column(
                      children: subjects
                          .map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _SubjectCard(
                                subject: s,
                                onEdit: () => _openSubjectSheet(
                                  context,
                                  ref,
                                  existing: s,
                                ),
                                onDelete: () => _deleteSubject(context, ref, s),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],

                // ── Achievements ─────────────────────────────────────────
                if (!showChecklist || achvsHasData) ...[
                  SectionHeader(
                    title: 'Achievements & Awards',
                    action: 'Add',
                    onAction: () => _openAchievementSheet(context, ref),
                  ),
                  _AsyncSection(
                    async: achievementsAsync,
                    emptyIcon: Icons.emoji_events_rounded,
                    emptyLabel: 'No achievements yet',
                    emptyAction: 'Log your first achievement',
                    onAdd: () => _openAchievementSheet(context, ref),
                    builder: (items) => Column(
                      children: items
                          .map(
                            (a) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _AchievementCard(
                                achievement: a,
                                onEdit: () => _openAchievementSheet(
                                  context,
                                  ref,
                                  existing: a,
                                ),
                                onDelete: () =>
                                    _deleteAchievement(context, ref, a),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],

                // ── Leadership ───────────────────────────────────────────
                if (!showChecklist || leadHasData) ...[
                  SectionHeader(
                    title: 'Leadership & Activities',
                    action: 'Add',
                    onAction: () => _openLeadershipSheet(context, ref),
                  ),
                  _AsyncSection(
                    async: leadershipAsync,
                    emptyIcon: Icons.shield_rounded,
                    emptyLabel: 'No roles yet',
                    emptyAction: 'Add a leadership role',
                    onAdd: () => _openLeadershipSheet(context, ref),
                    builder: (roles) => Column(
                      children: roles
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _LeadershipCard(
                                role: r,
                                onEdit: () => _openLeadershipSheet(
                                  context,
                                  ref,
                                  existing: r,
                                ),
                                onDelete: () => _deleteRole(context, ref, r),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // ── Living Application Vault ──────────────────────────────
                _PortfolioButton(
                  uid: ref.read(currentUidProvider) ?? '',
                  profile: profile,
                  subjects: subjects,
                  achievements: achievements,
                  leadership: leadership,
                  competitions: myCompetitionsAsync.valueOrNull ?? [],
                ),
                const SizedBox(height: 10),
                _LorButton(
                  displayName: displayName,
                  profile: profile,
                  subjects: subjects,
                  achievements: achievements,
                  leadership: leadership,
                  competitions: myCompetitionsAsync.valueOrNull ?? [],
                ),
                const SizedBox(height: 10),

                // ── Portfolio Analytics ───────────────────────────────────
                const _PortfolioAnalyticsSection(),
                const SizedBox(height: 24),

                // ── LOR Requests ──────────────────────────────────────────
                _LorRequestsSection(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Widget _appBar(
    BuildContext context,
    WidgetRef ref, {
    bool hasSoonDeadline = false,
  }) => SliverAppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    floating: true,
    snap: true,
    toolbarHeight: 64,
    flexibleSpace: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Achievement Vault',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _IconBtn(
                    icon: Icons.notifications_outlined,
                    onTap: () => _openDeadlinesSheet(context, ref),
                  ),
                  if (hasSoonDeadline)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.rose,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              KeyedSubtree(
                key: TourKeys.settingsGear,
                child: _IconBtn(
                  icon: Icons.settings_outlined,
                  onTap: () => _openSettingsSheet(context, ref),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  void _openDeadlinesSheet(BuildContext ctx, WidgetRef ref) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DeadlinesSheet(),
    );
  }

  void _openSettingsSheet(BuildContext ctx, WidgetRef ref) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _SettingsSheet(),
    );
  }

  String _uid(WidgetRef ref) => ref.read(currentUidProvider) ?? '';

  // ─── Subject CRUD ─────────────────────────────────────────────────────────

  void _openSubjectSheet(BuildContext ctx, WidgetRef ref, {Subject? existing}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SubjectSheet(
        existing: existing,
        onSave: (s) async {
          final uid = _uid(ref);
          final fs = ref.read(firestoreServiceProvider);
          try {
            if (existing == null) {
              await fs.addSubject(uid, s);
              await fs.addXp(uid, Gamification.xpPerSubject);
              await maybeAwardBonusXp(fs, uid);
            } else {
              await fs.updateSubject(uid, s.copyWith(id: existing.id));
            }
          } catch (e) {
            FirestoreService.logError('saveSubject', e);
          }
        },
      ),
    );
  }

  void _deleteSubject(BuildContext ctx, WidgetRef ref, Subject s) async {
    final confirmed = await _confirmDelete(ctx, s.name);
    if (!confirmed) return;
    try {
      await ref.read(firestoreServiceProvider).deleteSubject(_uid(ref), s.id!);
    } catch (e) {
      FirestoreService.logError('deleteSubject', e);
    }
  }

  // ─── Achievement CRUD ─────────────────────────────────────────────────────

  void _openAchievementSheet(
    BuildContext ctx,
    WidgetRef ref, {
    Achievement? existing,
  }) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AchievementSheet(
        existing: existing,
        onSave: (a) async {
          final uid = _uid(ref);
          final fs = ref.read(firestoreServiceProvider);
          try {
            if (existing == null) {
              final isFirst =
                  ref.read(achievementsProvider).valueOrNull?.isEmpty ?? true;
              await fs.addAchievement(uid, a);
              await fs.addXp(uid, Gamification.xpPerAchievement);
              await maybeAwardBonusXp(fs, uid);
              if (isFirst) {
                showCelebrationToast(
                  'First achievement logged!',
                  icon: Icons.emoji_events_rounded,
                );
              }
            } else {
              await fs.updateAchievement(uid, a.copyWith(id: existing.id));
            }
          } catch (e) {
            FirestoreService.logError('saveAchievement', e);
          }
        },
      ),
    );
  }

  void _deleteAchievement(
    BuildContext ctx,
    WidgetRef ref,
    Achievement a,
  ) async {
    final confirmed = await _confirmDelete(ctx, a.title);
    if (!confirmed) return;
    try {
      await ref
          .read(firestoreServiceProvider)
          .deleteAchievement(_uid(ref), a.id!);
    } catch (e) {
      FirestoreService.logError('deleteAchievement', e);
    }
  }

  // ─── Leadership CRUD ──────────────────────────────────────────────────────

  void _openLeadershipSheet(
    BuildContext ctx,
    WidgetRef ref, {
    LeadershipRole? existing,
  }) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LeadershipSheet(
        existing: existing,
        onSave: (r) async {
          final uid = _uid(ref);
          final fs = ref.read(firestoreServiceProvider);
          try {
            if (existing == null) {
              await fs.addLeadershipRole(uid, r);
            } else {
              await fs.updateLeadershipRole(uid, r.copyWith(id: existing.id));
            }
          } catch (e) {
            FirestoreService.logError('saveRole', e);
          }
        },
      ),
    );
  }

  void _deleteRole(BuildContext ctx, WidgetRef ref, LeadershipRole r) async {
    final confirmed = await _confirmDelete(ctx, r.role);
    if (!confirmed) return;
    try {
      await ref
          .read(firestoreServiceProvider)
          .deleteLeadershipRole(_uid(ref), r.id!);
    } catch (e) {
      FirestoreService.logError('deleteRole', e);
    }
  }

  // ─── University Application CRUD ─────────────────────────────────────────

  void _openUniversityApplicationSheet(
    BuildContext ctx,
    WidgetRef ref, {
    UniversityApplication? existing,
  }) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UniversityApplicationSheet(
        existing: existing,
        onSave: (a) async {
          final uid = _uid(ref);
          final fs = ref.read(firestoreServiceProvider);
          try {
            if (existing == null) {
              await fs.addUniversityApplication(uid, a);
            } else {
              await fs.updateUniversityApplication(
                uid,
                a.copyWith(id: existing.id),
              );
            }
          } catch (e) {
            FirestoreService.logError('saveUniversityApplication', e);
          }
        },
      ),
    );
  }

  void _deleteUniversityApplication(
    BuildContext ctx,
    WidgetRef ref,
    UniversityApplication a,
  ) async {
    final confirmed = await _confirmDelete(ctx, a.name);
    if (!confirmed) return;
    try {
      await ref
          .read(firestoreServiceProvider)
          .deleteUniversityApplication(_uid(ref), a.id!);
    } catch (e) {
      FirestoreService.logError('deleteUniversityApplication', e);
    }
  }

  // ─── My Competitions ──────────────────────────────────────────────────────

  void _goToMatchmaker(BuildContext ctx) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text('Opening Matchmaker to find competitions...'),
        backgroundColor: AppColors.surfaceBright,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
    ctx.go('/matchmaker');
  }

  void _deleteMyCompetition(
    BuildContext ctx,
    WidgetRef ref,
    MyCompetition c,
  ) async {
    final confirmed = await _confirmDelete(ctx, c.name);
    if (!confirmed) return;
    try {
      await ref
          .read(firestoreServiceProvider)
          .removeMyCompetition(_uid(ref), c.name);
    } catch (e) {
      FirestoreService.logError('removeMyCompetition', e);
    }
  }

  // ─── Confirm delete dialog ────────────────────────────────────────────────

  Future<bool> _confirmDelete(BuildContext ctx, String name) async {
    return await showDialog<bool>(
          context: ctx,
          builder: (c) => AlertDialog(
            backgroundColor: AppColors.surfaceElevated,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.border),
            ),
            title: Text(
              'Delete entry',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'Remove "$name"? This cannot be undone.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text(
                  'Delete',
                  style: TextStyle(
                    color: AppColors.rose,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }
}

// ─── Profile header ───────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String initials;
  final String email;
  final int totalXp;
  final bool isLoading;
  final VoidCallback? onShare;

  const _ProfileHeader({
    required this.displayName,
    required this.initials,
    required this.email,
    this.totalXp = 0,
    this.isLoading = false,
    this.onShare,
  });

  Widget _skeleton(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceBright,
      borderRadius: BorderRadius.circular(4),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final xp = Gamification.xpProgress(totalXp);
    return GlowCard(
      glowColor: AppColors.primary,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.emerald,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLoading)
                  _skeleton(140, 20)
                else
                  Text(
                    displayName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                if (isLoading) ...[
                  const SizedBox(height: 6),
                  _skeleton(180, 13),
                ] else if (email.isNotEmpty)
                  Text(
                    email,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Level ${xp.level}',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearPercentIndicator(
                          lineHeight: 5,
                          percent: xp.progress,
                          padding: EdgeInsets.zero,
                          barRadius: const Radius.circular(3),
                          backgroundColor: AppColors.surfaceBright,
                          progressColor: AppColors.gold,
                          animation: true,
                          animationDuration: 400,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${xp.xpIntoLevel}/${xp.xpForLevel} XP',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onShare != null)
            IconButton(
              onPressed: onShare,
              tooltip: 'Share your progress',
              icon: Icon(Icons.ios_share_rounded, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}

// ─── Quick stats ──────────────────────────────────────────────────────────────

class _QuickStatsRow extends StatelessWidget {
  final double? avgScore;
  final int? subjectCount;
  final int? awardCount;
  final int? roleCount;
  final int? competitionCount;
  final int? universityCount;
  final int? scholarshipCount;

  const _QuickStatsRow({
    required this.avgScore,
    required this.subjectCount,
    required this.awardCount,
    required this.roleCount,
    required this.competitionCount,
    required this.universityCount,
    required this.scholarshipCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Row 1 — three tiles
        Row(
          children: [
            Expanded(
              child: _StatCard(
                value: avgScore != null
                    ? '${avgScore!.toStringAsFixed(1)}%'
                    : '--',
                label: 'Avg Score',
                icon: Icons.trending_up_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                value: subjectCount == null ? '···' : '$subjectCount',
                label: 'Subjects',
                icon: Icons.book_rounded,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                value: awardCount == null ? '···' : '$awardCount',
                label: 'Awards',
                icon: Icons.emoji_events_rounded,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 2 — three tiles
        Row(
          children: [
            Expanded(
              child: _StatCard(
                value: roleCount == null ? '···' : '$roleCount',
                label: 'Roles',
                icon: Icons.shield_rounded,
                color: AppColors.violet,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                value: competitionCount == null ? '···' : '$competitionCount',
                label: 'Competitions',
                icon: Icons.flag_rounded,
                color: AppColors.rose,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                value: universityCount == null ? '···' : '$universityCount',
                label: 'Universities',
                icon: Icons.school_rounded,
                color: AppColors.teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 3 — scholarships (wide tile)
        _ScholarshipsStatTile(count: scholarshipCount),
      ],
    );
  }
}

class _ScholarshipsStatTile extends StatelessWidget {
  final int? count;
  const _ScholarshipsStatTile({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.emerald.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.school_rounded,
              size: 16,
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count == null ? '···' : '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Scholarships saved',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const Spacer(),
          Text(
            'Scholarship Finder →',
            style: TextStyle(
              color: AppColors.emerald,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(label, style: Theme.of(context).textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}

// ─── Profile checklist card ───────────────────────────────────────────────────

class _ProfileChecklistCard extends StatelessWidget {
  final bool competitionsHasData;
  final bool universityAppsHasData;
  final bool scholarshipsHasData;
  final bool subjectsHasData;
  final bool achievementsHasData;
  final bool leadershipHasData;
  final VoidCallback onAddCompetition;
  final VoidCallback onAddUniversityApp;
  final VoidCallback onAddScholarship;
  final VoidCallback onAddSubject;
  final VoidCallback onAddAchievement;
  final VoidCallback onAddLeadership;

  const _ProfileChecklistCard({
    required this.competitionsHasData,
    required this.universityAppsHasData,
    required this.scholarshipsHasData,
    required this.subjectsHasData,
    required this.achievementsHasData,
    required this.leadershipHasData,
    required this.onAddCompetition,
    required this.onAddUniversityApp,
    required this.onAddScholarship,
    required this.onAddSubject,
    required this.onAddAchievement,
    required this.onAddLeadership,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryGlow,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.checklist_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Complete Your Profile',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Build a complete profile to unlock your full Strategy Hub score.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          _ChecklistRow(
            'My Competitions',
            competitionsHasData,
            onAddCompetition,
          ),
          _ChecklistRow(
            'University Applications',
            universityAppsHasData,
            onAddUniversityApp,
          ),
          _ChecklistRow(
            'My Scholarships',
            scholarshipsHasData,
            onAddScholarship,
          ),
          _ChecklistRow('Academic Subjects', subjectsHasData, onAddSubject),
          _ChecklistRow(
            'Achievements & Awards',
            achievementsHasData,
            onAddAchievement,
          ),
          _ChecklistRow(
            'Leadership & Activities',
            leadershipHasData,
            onAddLeadership,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  final String label;
  final bool done;
  final VoidCallback onAdd;
  final bool isLast;

  const _ChecklistRow(this.label, this.done, this.onAdd, {this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: done ? AppColors.emerald : AppColors.borderLight,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: done ? AppColors.textSecondary : AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
          if (!done)
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primaryGlow,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.primary.withAlpha(60)),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Async section wrapper ────────────────────────────────────────────────────

class _AsyncSection<T> extends StatelessWidget {
  final AsyncValue<List<T>> async;
  final IconData emptyIcon;
  final String emptyLabel;
  final String emptyAction;
  final VoidCallback onAdd;
  final Widget Function(List<T>) builder;

  const _AsyncSection({
    required this.async,
    required this.emptyIcon,
    required this.emptyLabel,
    required this.emptyAction,
    required this.onAdd,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return async.when(
      loading: () => Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Error loading data: $e',
          style: TextStyle(color: AppColors.rose, fontSize: 13),
        ),
      ),
      data: (items) => items.isEmpty
          ? _EmptyState(
              icon: emptyIcon,
              label: emptyLabel,
              action: emptyAction,
              onTap: onAdd,
            )
          : builder(items),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String label;
  final String action;
  final VoidCallback onTap;

  const _EmptyState({
    required this.icon,
    required this.label,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: AppColors.textMuted),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                action,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Subject card ─────────────────────────────────────────────────────────────

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SubjectCard({
    required this.subject,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: subject.accentColor.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(subject.icon, size: 20, color: subject.accentColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      subject.grade,
                      style: TextStyle(
                        color: subject.accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearPercentIndicator(
                        lineHeight: 5,
                        percent: subject.percentage,
                        backgroundColor: AppColors.border,
                        progressColor: subject.accentColor,
                        barRadius: const Radius.circular(4),
                        padding: EdgeInsets.zero,
                        animation: true,
                        animationDuration: 800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${subject.score.toInt()}%',
                      style: TextStyle(
                        color: subject.accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CardActions(onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}

// ─── Achievement card ─────────────────────────────────────────────────────────

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AchievementCard({
    required this.achievement,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: achievement.accentColor.withAlpha(50),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: achievement.accentColor.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: achievement.accentColor.withAlpha(60)),
            ),
            child: Icon(
              achievement.icon,
              size: 22,
              color: achievement.accentColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    CategoryBadge(
                      label: achievement.level,
                      color: achievement.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  achievement.organization,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  DateFormat('d MMM yyyy').format(achievement.date),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CardActions(onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}

// ─── Leadership card ──────────────────────────────────────────────────────────

class _LeadershipCard extends StatelessWidget {
  final LeadershipRole role;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LeadershipCard({
    required this.role,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  role.accentColor.withAlpha(60),
                  role.accentColor.withAlpha(20),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(role.icon, size: 22, color: role.accentColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      role.role,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: role.accentColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${role.memberCount} members',
                        style: TextStyle(
                          color: role.accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  role.organization,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  role.period,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CardActions(onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}

// ─── Shared card actions ──────────────────────────────────────────────────────

class _CardActions extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CardActions({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionBtn(
          icon: Icons.edit_rounded,
          color: AppColors.primary,
          onTap: onEdit,
        ),
        const SizedBox(height: 6),
        _ActionBtn(
          icon: Icons.delete_outline_rounded,
          color: AppColors.rose,
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Modal sheets
// ═══════════════════════════════════════════════════════════════════════════════

// ─── Shared sheet chrome ──────────────────────────────────────────────────────

class _SheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final String saveLabel;
  final bool isSaving;
  final VoidCallback onSave;

  const _SheetScaffold({
    required this.title,
    required this.children,
    required this.saveLabel,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
          const SizedBox(height: 20),
          ClickableCursor(
            child: GestureDetector(
              onTap: isSaving ? null : onSave,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 50,
                decoration: BoxDecoration(
                  gradient: isSaving
                      ? null
                      : LinearGradient(
                          colors: [AppColors.primary, AppColors.violet],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                  color: isSaving ? AppColors.surfaceElevated : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textMuted,
                        ),
                      )
                    : Text(
                        saveLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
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

// ─── Palette picker ───────────────────────────────────────────────────────────

class _ColorPicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _ColorPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: AppPalette.keys.map((key) {
        final color = AppPalette.color(key);
        final isSelected = key == selected;
        return GestureDetector(
          onTap: () => onSelect(key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: color.withAlpha(120), blurRadius: 8)]
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _IconPicker extends StatelessWidget {
  final List<String> keys;
  final IconData Function(String) resolve;
  final String selected;
  final ValueChanged<String> onSelect;
  final Color color;

  const _IconPicker({
    required this.keys,
    required this.resolve,
    required this.selected,
    required this.onSelect,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: keys.map((k) {
        final isSelected = k == selected;
        return GestureDetector(
          onTap: () => onSelect(k),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withAlpha(40)
                  : AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? color : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Icon(
              resolve(k),
              size: 18,
              color: isSelected ? color : AppColors.textMuted,
            ),
          ),
        );
      }).toList(),
    );
  }
}

Widget _fieldLabel(String label) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: Text(
    label,
    style: TextStyle(
      color: AppColors.textMuted,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
  ),
);

// ─── Subject sheet ────────────────────────────────────────────────────────────

class _SubjectSheet extends StatefulWidget {
  final Subject? existing;
  final Future<void> Function(Subject) onSave;

  const _SubjectSheet({this.existing, required this.onSave});

  @override
  State<_SubjectSheet> createState() => _SubjectSheetState();
}

class _SubjectSheetState extends State<_SubjectSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _code = TextEditingController(
    text: widget.existing?.code ?? '',
  );
  late double _score = widget.existing?.score ?? 80;
  late String _colorKey = widget.existing?.colorKey ?? 'primary';
  late String _iconKey = widget.existing?.iconKey ?? 'math';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _SheetScaffold(
        title: widget.existing == null ? 'Add Subject' : 'Edit Subject',
        isSaving: _saving,
        saveLabel: widget.existing == null ? 'Add Subject' : 'Save Changes',
        onSave: _save,
        children: [
          _fieldLabel('Subject Name'),
          _Field(controller: _name, hint: 'e.g. Mathematical Methods'),
          const SizedBox(height: 14),
          _fieldLabel('Code'),
          _Field(controller: _code, hint: 'e.g. MATH'),
          const SizedBox(height: 14),
          _fieldLabel('Score - ${_score.toInt()}%'),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppPalette.color(_colorKey),
              thumbColor: AppPalette.color(_colorKey),
              inactiveTrackColor: AppColors.border,
              overlayColor: AppPalette.color(_colorKey).withAlpha(30),
            ),
            child: Slider(
              value: _score,
              min: 0,
              max: 100,
              divisions: 100,
              onChanged: (v) => setState(() => _score = v),
            ),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Colour'),
          _ColorPicker(
            selected: _colorKey,
            onSelect: (k) => setState(() => _colorKey = k),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Icon'),
          _IconPicker(
            keys: AppIcons.subjectKeys,
            resolve: AppIcons.subject,
            selected: _iconKey,
            onSelect: (k) => setState(() => _iconKey = k),
            color: AppPalette.color(_colorKey),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await widget.onSave(
      Subject(
        name: _name.text.trim(),
        code: _code.text.trim().toUpperCase(),
        score: _score,
        maxScore: 100,
        colorKey: _colorKey,
        iconKey: _iconKey,
      ),
    );
    if (mounted) Navigator.pop(context);
  }
}

// ─── Achievement sheet ────────────────────────────────────────────────────────

class _AchievementSheet extends StatefulWidget {
  final Achievement? existing;
  final Future<void> Function(Achievement) onSave;

  const _AchievementSheet({this.existing, required this.onSave});

  @override
  State<_AchievementSheet> createState() => _AchievementSheetState();
}

class _AchievementSheetState extends State<_AchievementSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController _org = TextEditingController(
    text: widget.existing?.organization ?? '',
  );
  late final TextEditingController _desc = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late String _level = widget.existing?.level ?? Achievement.levels.first;
  late String _colorKey = widget.existing?.colorKey ?? 'gold';
  late String _iconKey = widget.existing?.iconKey ?? 'trophy';
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _org.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _SheetScaffold(
        title: widget.existing == null ? 'Add Achievement' : 'Edit Achievement',
        isSaving: _saving,
        saveLabel: widget.existing == null ? 'Add Achievement' : 'Save Changes',
        onSave: _save,
        children: [
          _fieldLabel('Title'),
          _Field(controller: _title, hint: 'e.g. Science Olympiad - Gold'),
          const SizedBox(height: 14),
          _fieldLabel('Organisation'),
          _Field(controller: _org, hint: 'e.g. Science Olympiad Australia'),
          const SizedBox(height: 14),
          _fieldLabel('Description (optional)'),
          _Field(controller: _desc, hint: 'Brief description', maxLines: 2),
          const SizedBox(height: 14),
          _fieldLabel('Date'),
          ClickableCursor(
            child: GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: AppColors.primary,
                        onPrimary: Colors.white,
                        surface: AppColors.surfaceElevated,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('d MMMM yyyy').format(_date),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Level'),
          _DropdownField<String>(
            value: _level,
            items: Achievement.levels,
            onChanged: (v) => setState(() => _level = v!),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Colour'),
          _ColorPicker(
            selected: _colorKey,
            onSelect: (k) => setState(() => _colorKey = k),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Icon'),
          _IconPicker(
            keys: AppIcons.achievementKeys,
            resolve: AppIcons.achievement,
            selected: _iconKey,
            onSelect: (k) => setState(() => _iconKey = k),
            color: AppPalette.color(_colorKey),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await widget.onSave(
      Achievement(
        title: _title.text.trim(),
        organization: _org.text.trim(),
        description: _desc.text.trim(),
        date: _date,
        level: _level,
        colorKey: _colorKey,
        iconKey: _iconKey,
      ),
    );
    if (mounted) Navigator.pop(context);
  }
}

// ─── Leadership sheet ─────────────────────────────────────────────────────────

class _LeadershipSheet extends StatefulWidget {
  final LeadershipRole? existing;
  final Future<void> Function(LeadershipRole) onSave;

  const _LeadershipSheet({this.existing, required this.onSave});

  @override
  State<_LeadershipSheet> createState() => _LeadershipSheetState();
}

class _LeadershipSheetState extends State<_LeadershipSheet> {
  late final TextEditingController _role = TextEditingController(
    text: widget.existing?.role ?? '',
  );
  late final TextEditingController _org = TextEditingController(
    text: widget.existing?.organization ?? '',
  );
  late final TextEditingController _period = TextEditingController(
    text: widget.existing?.period ?? '',
  );
  late final TextEditingController _count = TextEditingController(
    text: widget.existing != null ? '${widget.existing!.memberCount}' : '',
  );
  late String _colorKey = widget.existing?.colorKey ?? 'primary';
  late String _iconKey = widget.existing?.iconKey ?? 'group';
  bool _saving = false;

  @override
  void dispose() {
    _role.dispose();
    _org.dispose();
    _period.dispose();
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _SheetScaffold(
        title: widget.existing == null ? 'Add Leadership Role' : 'Edit Role',
        isSaving: _saving,
        saveLabel: widget.existing == null ? 'Add Role' : 'Save Changes',
        onSave: _save,
        children: [
          _fieldLabel('Role Title'),
          _Field(controller: _role, hint: 'e.g. Club President'),
          const SizedBox(height: 14),
          _fieldLabel('Organisation'),
          _Field(controller: _org, hint: 'e.g. Robotics Club'),
          const SizedBox(height: 14),
          _fieldLabel('Period'),
          _Field(controller: _period, hint: 'e.g. Jan 2025 – Present'),
          const SizedBox(height: 14),
          _fieldLabel('Member Count'),
          _Field(
            controller: _count,
            hint: '0',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 14),
          _fieldLabel('Colour'),
          _ColorPicker(
            selected: _colorKey,
            onSelect: (k) => setState(() => _colorKey = k),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Icon'),
          _IconPicker(
            keys: AppIcons.leadershipKeys,
            resolve: AppIcons.leadership,
            selected: _iconKey,
            onSelect: (k) => setState(() => _iconKey = k),
            color: AppPalette.color(_colorKey),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_role.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await widget.onSave(
      LeadershipRole(
        role: _role.text.trim(),
        organization: _org.text.trim(),
        period: _period.text.trim(),
        memberCount: int.tryParse(_count.text) ?? 0,
        colorKey: _colorKey,
        iconKey: _iconKey,
      ),
    );
    if (mounted) Navigator.pop(context);
  }
}

// ─── Shared field widgets ─────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _Field({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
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
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceElevated,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text('$i')))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─── My Competitions section ──────────────────────────────────────────────────

class _MyCompetitionsSection extends StatelessWidget {
  final AsyncValue<List<MyCompetition>> async;
  final void Function(MyCompetition) onDelete;

  const _MyCompetitionsSection({required this.async, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'My Competitions'),
        async.when(
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Could not load competitions: $e',
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
          data: (items) => items.isEmpty
              ? _emptyState(context)
              : Column(
                  children: items
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _MyCompetitionCard(
                            comp: c,
                            onDelete: () => onDelete(c),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.borderLight),
    ),
    child: Row(
      children: [
        Icon(Icons.emoji_events_outlined, size: 24, color: AppColors.textMuted),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No saved competitions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Tap "Register Now" on any competition in the Matchmaker to save it here.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MyCompetitionCard extends StatelessWidget {
  final MyCompetition comp;
  final VoidCallback onDelete;

  const _MyCompetitionCard({required this.comp, required this.onDelete});

  Color get _accent => switch (comp.categoryKey) {
    'math' => AppColors.primary,
    'physics' => AppColors.teal,
    'essay' => AppColors.violet,
    'science' => AppColors.emerald,
    'cs' => AppColors.amber,
    _ => AppColors.textSecondary,
  };

  IconData get _icon => switch (comp.categoryKey) {
    'math' => Icons.functions_rounded,
    'physics' => Icons.science_rounded,
    'essay' => Icons.edit_document,
    'science' => Icons.biotech_rounded,
    'cs' => Icons.code_rounded,
    _ => Icons.emoji_events_rounded,
  };

  Future<void> _launch() async {
    if (comp.url == null) return;
    final uri = Uri.parse(comp.url!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy');
    final days = comp.daysUntil;
    final urgentColor = comp.isPast
        ? AppColors.textMuted
        : days <= 7
        ? AppColors.rose
        : days <= 30
        ? AppColors.amber
        : AppColors.emerald;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: comp.isPast
              ? AppColors.border
              : comp.isUrgent
              ? urgentColor.withAlpha(80)
              : _accent.withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _accent.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _icon,
              size: 18,
              color: comp.isPast ? AppColors.textMuted : _accent,
            ),
          ),
          const SizedBox(width: 12),

          // Name + deadline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comp.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: comp.isPast
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.event_rounded, size: 11, color: urgentColor),
                    const SizedBox(width: 4),
                    Text(
                      fmt.format(comp.deadline),
                      style: TextStyle(
                        color: urgentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Days pill + register button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Days pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: urgentColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: urgentColor.withAlpha(60)),
                ),
                child: Text(
                  comp.isPast ? 'Closed' : '$days d',
                  style: TextStyle(
                    color: urgentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (comp.url != null && !comp.isPast) ...[
                const SizedBox(height: 6),
                ClickableCursor(
                  child: GestureDetector(
                    onTap: _launch,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _accent.withAlpha(60)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Register',
                            style: TextStyle(
                              color: _accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 10,
                            color: _accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(width: 8),
          _ActionBtn(
            icon: Icons.delete_outline_rounded,
            color: AppColors.rose,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

// ─── My Scholarships section ──────────────────────────────────────────────────

class _MyScholarshipsSection extends ConsumerWidget {
  final AsyncValue<List<MyScholarship>> async;

  const _MyScholarshipsSection({required this.async});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'My Scholarships'),
        async.when(
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Could not load scholarships: $e',
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
          data: (items) => items.isEmpty
              ? _emptyState(context)
              : Column(
                  children: items
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _MyScholarshipCard(
                            scholarship: s,
                            onRemove: () {
                              final uid = ref.read(currentUidProvider);
                              if (uid == null) return;
                              ref
                                  .read(firestoreServiceProvider)
                                  .removeMyScholarship(uid, s.name);
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.borderLight),
    ),
    child: Row(
      children: [
        Icon(Icons.school_outlined, size: 24, color: AppColors.textMuted),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No scholarships saved',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Tap "Save to Vault" on any scholarship in the Scholarship Finder.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MyScholarshipCard extends StatelessWidget {
  final MyScholarship scholarship;
  final VoidCallback onRemove;

  const _MyScholarshipCard({required this.scholarship, required this.onRemove});

  Color get _accent => switch (scholarship.category) {
    'merit' => AppColors.amber,
    'need' => AppColors.violet,
    'exchange' => AppColors.teal,
    _ => AppColors.primary,
  };

  IconData get _icon => switch (scholarship.category) {
    'merit' => Icons.emoji_events_rounded,
    'need' => Icons.favorite_rounded,
    'exchange' => Icons.flight_rounded,
    _ => Icons.school_rounded,
  };

  Future<void> _launch() async {
    if (scholarship.url == null) return;
    final uri = Uri.parse(scholarship.url!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy');
    final days = scholarship.daysUntil;
    final urgentColor = scholarship.isPast
        ? AppColors.textMuted
        : days <= 7
        ? AppColors.rose
        : days <= 30
        ? AppColors.amber
        : AppColors.emerald;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scholarship.isPast ? AppColors.border : _accent.withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _accent.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _icon,
              size: 18,
              color: scholarship.isPast ? AppColors.textMuted : _accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scholarship.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scholarship.isPast
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  scholarship.provider,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.event_rounded, size: 11, color: urgentColor),
                    const SizedBox(width: 4),
                    Text(
                      fmt.format(scholarship.deadline),
                      style: TextStyle(
                        color: urgentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: urgentColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: urgentColor.withAlpha(60)),
                ),
                child: Text(
                  scholarship.isPast ? 'Closed' : '$days d',
                  style: TextStyle(
                    color: urgentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (scholarship.url != null && !scholarship.isPast) ...[
                const SizedBox(height: 6),
                ClickableCursor(
                  child: GestureDetector(
                    onTap: _launch,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _accent.withAlpha(60)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Apply',
                            style: TextStyle(
                              color: _accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 10,
                            color: _accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              ClickableCursor(
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.rose.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.rose.withAlpha(50)),
                    ),
                    child: Text(
                      'Remove',
                      style: TextStyle(
                        color: AppColors.rose,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── University Applications section ─────────────────────────────────────────

class _UniversityApplicationsSection extends StatelessWidget {
  final AsyncValue<List<UniversityApplication>> async;
  final VoidCallback onAdd;
  final void Function(UniversityApplication) onEdit;
  final void Function(UniversityApplication) onDelete;

  const _UniversityApplicationsSection({
    required this.async,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'University Applications',
          action: 'Add',
          onAction: onAdd,
        ),
        async.when(
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Could not load applications: $e',
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
          data: (items) => items.isEmpty
              ? _emptyState(context)
              : Column(
                  children: items
                      .map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _UniversityApplicationCard(
                            app: a,
                            onEdit: () => onEdit(a),
                            onDelete: () => onDelete(a),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) => ClickableCursor(
    child: GestureDetector(
      onTap: onAdd,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(Icons.school_outlined, size: 32, color: AppColors.textMuted),
            const SizedBox(height: 10),
            Text(
              'No universities yet',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add the universities you are applying to and track your progress.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Tap to add your first application',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _UniversityApplicationCard extends StatelessWidget {
  final UniversityApplication app;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _UniversityApplicationCard({
    required this.app,
    required this.onEdit,
    required this.onDelete,
  });

  static Color _statusColor(ApplicationStatus s) => switch (s) {
    ApplicationStatus.researching => AppColors.textMuted,
    ApplicationStatus.preparing => AppColors.primary,
    ApplicationStatus.submitted => AppColors.teal,
    ApplicationStatus.interview => AppColors.amber,
    ApplicationStatus.offer => AppColors.violet,
    ApplicationStatus.accepted => AppColors.emerald,
    ApplicationStatus.rejected => AppColors.rose,
  };

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy');
    final color = _statusColor(app.status);
    final days = app.deadline.difference(DateTime.now()).inDays;
    final isPast = app.deadline.isBefore(DateTime.now());
    final deadlineColor = isPast
        ? AppColors.textMuted
        : days <= 14
        ? AppColors.rose
        : days <= 60
        ? AppColors.amber
        : AppColors.emerald;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon column
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.school_rounded, size: 18, color: color),
          ),
          const SizedBox(width: 12),

          // Text column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  app.program,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withAlpha(60)),
                      ),
                      child: Text(
                        app.status.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Deadline
                    Icon(Icons.event_rounded, size: 11, color: deadlineColor),
                    const SizedBox(width: 3),
                    Text(
                      fmt.format(app.deadline),
                      style: TextStyle(
                        color: deadlineColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action buttons
          Column(
            children: [
              _IconBtn(icon: Icons.edit_outlined, onTap: onEdit),
              const SizedBox(height: 4),
              _IconBtn(icon: Icons.delete_outline_rounded, onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── University Application bottom sheet ──────────────────────────────────────

class _UniversityApplicationSheet extends StatefulWidget {
  final UniversityApplication? existing;
  final Future<void> Function(UniversityApplication) onSave;

  const _UniversityApplicationSheet({this.existing, required this.onSave});

  @override
  State<_UniversityApplicationSheet> createState() =>
      _UniversityApplicationSheetState();
}

class _UniversityApplicationSheetState
    extends State<_UniversityApplicationSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _program = TextEditingController(
    text: widget.existing?.program ?? '',
  );
  late final TextEditingController _portal = TextEditingController(
    text: widget.existing?.portalUrl ?? '',
  );
  late DateTime _deadline =
      widget.existing?.deadline ?? DateTime.now().add(const Duration(days: 90));
  late ApplicationStatus _status =
      widget.existing?.status ?? ApplicationStatus.researching;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _program.dispose();
    _portal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _SheetScaffold(
        title: widget.existing == null
            ? 'Add University Application'
            : 'Edit Application',
        isSaving: _saving,
        saveLabel: widget.existing == null ? 'Add Application' : 'Save Changes',
        onSave: _save,
        children: [
          _fieldLabel('University Name'),
          _Field(controller: _name, hint: 'e.g. University of Melbourne'),
          const SizedBox(height: 14),
          _fieldLabel('Program / Course'),
          _Field(controller: _program, hint: 'e.g. Bachelor of Science'),
          const SizedBox(height: 14),
          _fieldLabel('Application Portal URL (optional)'),
          _Field(controller: _portal, hint: 'https://...'),
          const SizedBox(height: 14),
          _fieldLabel('Application Deadline'),
          ClickableCursor(
            child: GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _deadline,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 730)),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: AppColors.primary,
                        onPrimary: Colors.white,
                        surface: AppColors.surfaceElevated,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _deadline = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('d MMMM yyyy').format(_deadline),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Status'),
          _DropdownField<ApplicationStatus>(
            value: _status,
            items: ApplicationStatus.values,
            onChanged: (v) => setState(() => _status = v!),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _program.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final portalRaw = _portal.text.trim();
    await widget.onSave(
      UniversityApplication(
        name: _name.text.trim(),
        program: _program.text.trim(),
        deadline: _deadline,
        portalUrl: portalRaw.isEmpty ? null : portalRaw,
        status: _status,
        savedAt: widget.existing?.savedAt ?? DateTime.now(),
      ),
    );
    if (mounted) Navigator.pop(context);
  }
}

// ─── Deadline urgency banner ──────────────────────────────────────────────────

class _DeadlineBanner extends StatelessWidget {
  final AsyncValue<List<MyCompetition>> async;

  const _DeadlineBanner({required this.async});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comps = async.valueOrNull;
    if (comps == null) return const SizedBox.shrink();

    final upcoming = comps.where((c) => !c.isPast).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    if (upcoming.isEmpty) return const SizedBox.shrink();

    final nearest = upcoming.first;
    final days = nearest.daysUntil;

    final Color accent = days <= 7
        ? AppColors.rose
        : days <= 30
        ? AppColors.amber
        : AppColors.primary;

    final String daysLabel = days == 1 ? '1 day' : '$days days';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClickableCursor(
        child: GestureDetector(
          onTap: nearest.url != null ? () => _launch(nearest.url!) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: accent.withAlpha(18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withAlpha(90)),
            ),
            child: Row(
              children: [
                const Text('⏳', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: nearest.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        TextSpan(
                          text: ' closes in $daysLabel',
                          style: TextStyle(
                            color: accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (nearest.url != null) ...[
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Register',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: accent,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── GCI card (Vault entry point) ────────────────────────────────────────────

String _gciCardLabel(int score) {
  if (score >= 800) return 'Exceptional';
  if (score >= 600) return 'Competitive';
  if (score >= 400) return 'Developing';
  if (score >= 200) return 'Early Stage';
  return 'Getting Started';
}

class _GciCard extends StatelessWidget {
  final UserProfile? profile;
  const _GciCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final score = profile?.gciScore;
    final hasScore = score != null && score > 0;
    final color = hasScore ? _irScoreColor(score ~/ 10) : AppColors.primary;
    // _irScoreColor uses /100 scale; GCI is /1000, so divide by 10 to map.

    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/gci'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withAlpha(70)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withAlpha(60)),
                ),
                child: Icon(
                  Icons.leaderboard_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasScore ? 'GCI Score' : 'Global Competitiveness Index',
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasScore
                          ? _gciCardLabel(score)
                          : 'Tap to calculate your score',
                      style: TextStyle(
                        color: hasScore ? color : AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: hasScore
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasScore) ...[
                Text(
                  '$score',
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  '/1000',
                  style: TextStyle(
                    color: color.withAlpha(160),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ] else
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── App-Shield card ──────────────────────────────────────────────────────────

class _AppShieldCard extends StatelessWidget {
  const _AppShieldCard();

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/shield'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withAlpha(55)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.violet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'App-Shield Audit',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Audit your application before submission.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── University Match card ────────────────────────────────────────────────────

class _UniversityMatchCard extends StatelessWidget {
  const _UniversityMatchCard();

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () =>
            showWaitlistDialog(context, featureName: 'University Match Score'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withAlpha(55)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.teal, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'University Match Score',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'See which universities fit your profile.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(18),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.gold.withAlpha(80)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, color: AppColors.gold, size: 10),
                    SizedBox(width: 4),
                    Text(
                      'PRO',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Profile Simulator card (locked) ─────────────────────────────────────────

class _ProfileSimulatorCard extends StatelessWidget {
  const _ProfileSimulatorCard();

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () =>
            showWaitlistDialog(context, featureName: 'Profile Simulator'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withAlpha(55)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.violet, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile Simulator',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'See how you compare to top applicants.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(18),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.gold.withAlpha(80)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, color: AppColors.gold, size: 10),
                    SizedBox(width: 4),
                    Text(
                      'PRO',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Curriculum Guide card ────────────────────────────────────────────────────

class _CurriculumGuideCard extends StatelessWidget {
  const _CurriculumGuideCard();

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/curriculum'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.teal.withAlpha(20),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.translate_rounded,
                  size: 17,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Curriculum Guide',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Grade equivalence across QCE, A-Levels, IB & AP',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizzesCard extends StatelessWidget {
  const _QuizzesCard();

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/quizzes'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.violet.withAlpha(20),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.quiz_outlined,
                  size: 17,
                  color: AppColors.violet,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quizzes',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Quick checks on strategy, essays & competitions',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Intelligence Report ──────────────────────────────────────────────────────

Color _irScoreColor(int score) {
  if (score >= 75) return AppColors.emerald;
  if (score >= 60) return AppColors.violet;
  if (score >= 45) return AppColors.amber;
  return AppColors.rose;
}

String _irAge(DateTime dt) {
  final d = DateTime.now().difference(dt).inDays;
  if (d == 0) return 'Today';
  if (d == 1) return '1 day ago';
  return '$d days ago';
}

// ── Section container ────────────────────────────────────────────────────────

class _IntelligenceReportSection extends ConsumerStatefulWidget {
  final String displayName;
  final UserProfile? profile;
  final List<Subject> subjects;
  final List<Achievement> achievements;
  final List<LeadershipRole> leadership;
  final List<MyCompetition> competitions;
  final VoidCallback onAddSubject;
  final VoidCallback onAddAchievement;
  final VoidCallback onAddLeadership;

  const _IntelligenceReportSection({
    required this.displayName,
    required this.profile,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
    required this.onAddSubject,
    required this.onAddAchievement,
    required this.onAddLeadership,
  });

  @override
  ConsumerState<_IntelligenceReportSection> createState() =>
      _IntelligenceReportSectionState();
}

class _IntelligenceReportSectionState
    extends ConsumerState<_IntelligenceReportSection> {
  bool _generating = false;
  String _streamText = '';
  String? _error;
  AchievementScoreResult? _scoreResult;

  @override
  void initState() {
    super.initState();
    _scoreResult = _calc();
    WidgetsBinding.instance.addPostFrameCallback((_) => _saveScore());
  }

  @override
  void didUpdateWidget(_IntelligenceReportSection old) {
    super.didUpdateWidget(old);
    if (old.subjects != widget.subjects ||
        old.achievements != widget.achievements ||
        old.leadership != widget.leadership ||
        old.competitions != widget.competitions ||
        old.profile != widget.profile) {
      final result = _calc();
      setState(() => _scoreResult = result);
      _saveScore(result);
    }
  }

  AchievementScoreResult _calc() => AchievementScoreCalculator.calculate(
    profile: widget.profile ?? UserProfile.defaults,
    subjects: widget.subjects,
    achievements: widget.achievements,
    leadership: widget.leadership,
    competitions: widget.competitions,
  );

  void _saveScore([AchievementScoreResult? result]) {
    final r = result ?? _scoreResult;
    if (r == null) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null || uid.isEmpty) return;
    ref
        .read(firestoreServiceProvider)
        .saveAchievementScore(uid, r.toMap())
        .ignore();
  }

  // Whether the user is currently out of free Intelligence Report
  // generations this month, re-derived at call time so a double tap right
  // as the gate flips cannot slip a generation through.
  bool _isGatedNow() {
    final isPaid =
        ref.read(entitlementPlanProvider).valueOrNull == 'strategic';
    if (isPaid) return false;
    final limit = resolveFeatureLimit(
      'intelligenceReport',
      ref.read(limitsConfigProvider).valueOrNull,
    );
    final used = ref.read(intelligenceReportUsageCountProvider).valueOrNull ?? 0;
    return remainingSessions(limit: limit, used: used) <= 0;
  }

  Future<void> _generate() async {
    if (_generating) return; // guard double taps

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    if (_isGatedNow()) return; // checked again, in case of a stale rebuild

    setState(() {
      _generating = true;
      _streamText = '';
      _error = null;
    });

    try {
      final stream = IntelligenceReportService.instance.streamReport(
        name: widget.displayName,
        yearLevel: widget.profile?.yearLevel ?? 'Unknown',
        interests: widget.profile?.interests ?? [],
        subjects: widget.subjects,
        achievements: widget.achievements,
        leadership: widget.leadership,
        competitions: widget.competitions,
      );

      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() => _streamText += chunk);
      }

      final now = DateTime.now();
      final report = IntelligenceReportService.parse(_streamText, now);
      if (report != null) {
        final fs = ref.read(firestoreServiceProvider);
        await fs.saveIntelligenceReport(uid, report);
        // Increment the monthly generation counter only after a successful,
        // already-saved report, so a failed or unparsable generation never
        // costs the user a generation.
        try {
          await fs.incrementUsage(uid, 'intelligenceReport');
        } catch (e) {
          FirestoreService.logError('incrementUsage(intelligenceReport)', e);
        }
      } else {
        if (mounted) {
          setState(
            () => _error = 'Could not parse the report. Please try again.',
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Analysis failed: $e');
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cachedReport = ref.watch(intelligenceReportProvider).valueOrNull;

    final isPaid =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
    final limit = resolveFeatureLimit(
      'intelligenceReport',
      ref.watch(limitsConfigProvider).valueOrNull,
    );
    final used = ref.watch(intelligenceReportUsageCountProvider).valueOrNull ?? 0;
    final remaining = remainingSessions(limit: limit, used: used);
    final isGated = !isPaid && remaining <= 0;

    final scoreCard = _scoreResult != null
        ? _AchievementScoreCard(
            result: _scoreResult!,
            onAddSubject: widget.onAddSubject,
            onAddAchievement: widget.onAddAchievement,
            onAddLeadership: widget.onAddLeadership,
          )
        : null;

    final Widget aiWidget;
    if (_error != null) {
      aiWidget = _IrErrorCard(message: _error!, onRetry: _generate);
    } else if (_generating) {
      aiWidget = _IrStreamingCard(text: _streamText);
    } else if (cachedReport != null) {
      aiWidget = _IrAiCard(
        report: cachedReport,
        onRegenerate: isGated ? null : _generate,
        isPaid: isPaid,
        remaining: remaining,
        limit: limit,
      );
    } else if (isGated) {
      aiWidget = _IrLockedGate(limit: limit);
    } else {
      aiWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isPaid) ...[
            Text(
              '$remaining of $limit reports left this month.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
          ],
          _IrGenerateButton(onTap: _generate),
        ],
      );
    }

    if (scoreCard == null) return aiWidget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [scoreCard, const SizedBox(height: 12), aiWidget],
    );
  }
}

// ── Generate button ──────────────────────────────────────────────────────────

class _IrGenerateButton extends StatelessWidget {
  final VoidCallback onTap;
  const _IrGenerateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withAlpha(70)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primaryGlow,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.primary.withAlpha(80)),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generate My Profile Report',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Analyses your full Vault and scores your university competitiveness.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Locked gate (free monthly limit reached, no cached report) ──────────────

class _IrLockedGate extends StatelessWidget {
  final int limit;
  const _IrLockedGate({required this.limit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withAlpha(70)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(18),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.gold.withAlpha(80)),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Intelligence Report',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "You've used your $limit free report this month.",
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(18),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.gold.withAlpha(80)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, color: AppColors.gold, size: 10),
                    SizedBox(width: 4),
                    Text(
                      'LIMIT',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Unlimited reports are part of Strategic, which is planned and '
            'currently waitlist only.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ClickableCursor(
            child: GestureDetector(
              onTap: () => showWaitlistDialog(
                context,
                featureName: 'Intelligence Report',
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
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 8),
                    Text(
                      'Join Priority Waitlist - \$39/month',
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
        ],
      ),
    );
  }
}

// ── Streaming / loading card ─────────────────────────────────────────────────

class _IrStreamingCard extends StatelessWidget {
  final String text;
  const _IrStreamingCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGlow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Analysing your profile…',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  height: 1.5,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Error card ───────────────────────────────────────────────────────────────

class _IrErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _IrErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.rose.withAlpha(60)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: AppColors.rose, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
          ClickableCursor(
            child: GestureDetector(
              onTap: onRetry,
              child: Text(
                'Retry',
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
    );
  }
}

// ── Achievement Score card ────────────────────────────────────────────────────

class _AchievementScoreCard extends StatelessWidget {
  final AchievementScoreResult result;
  final VoidCallback onAddSubject;
  final VoidCallback onAddAchievement;
  final VoidCallback onAddLeadership;

  const _AchievementScoreCard({
    required this.result,
    required this.onAddSubject,
    required this.onAddAchievement,
    required this.onAddLeadership,
  });

  VoidCallback? _tapFor(BuildContext context, ScoreImprovementAction action) {
    if (action.route != null) return () => context.go(action.route!);
    return switch (action.targetSection) {
      'subject' => onAddSubject,
      'achievement' => onAddAchievement,
      'leadership' => onAddLeadership,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final col = _irScoreColor(result.total);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: col.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Label ─────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: _IrSectionLabel('Achievement Score', col),
          ),

          // ── Circular indicator ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: CircularPercentIndicator(
                radius: 72,
                lineWidth: 10,
                percent: (result.total / 100).clamp(0.0, 1.0),
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${result.total}',
                      style: TextStyle(
                        color: col,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '/100',
                      style: TextStyle(
                        color: col.withAlpha(160),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                progressColor: col,
                backgroundColor: AppColors.border,
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ),
          ),

          // ── Category bars ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
            child: Column(
              children: [
                _ScoreCategoryBar('Academics', result.academics, 20),
                _ScoreCategoryBar('Leadership', result.leadership, 20),
                _ScoreCategoryBar('Research', result.research, 20),
                _ScoreCategoryBar('Competitions', result.competitions, 20),
                _ScoreCategoryBar('Community Impact', result.community, 10),
                _ScoreCategoryBar('Portfolio Quality', result.portfolio, 10),
              ],
            ),
          ),

          // ── Improvement actions ───────────────────────────────────────────
          if (result.improvements.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Divider(color: AppColors.border, height: 28),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IrSectionLabel(
                    'Next Fastest Ways to Improve',
                    AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                  ...result.improvements.map(
                    (action) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ScoreImprovementTile(
                        action: action,
                        onTap: _tapFor(context, action),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Score category bar ────────────────────────────────────────────────────────

class _ScoreCategoryBar extends StatelessWidget {
  final String label;
  final int score;
  final int max;
  const _ScoreCategoryBar(this.label, this.score, this.max);

  @override
  Widget build(BuildContext context) {
    final fraction = (score / max).clamp(0.0, 1.0);
    final colorScore = max == 20 ? score * 5 : score * 10; // scale to /100
    final color = _irScoreColor(colorScore);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 136,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 5,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 36,
            child: Text(
              '$score/$max',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Score improvement tile ────────────────────────────────────────────────────

class _ScoreImprovementTile extends StatelessWidget {
  final ScoreImprovementAction action;
  final VoidCallback? onTap;
  const _ScoreImprovementTile({required this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withAlpha(22),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.emerald.withAlpha(80)),
                ),
                child: Text(
                  '+${action.points} pts',
                  style: TextStyle(
                    color: AppColors.emerald,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action.description,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: AppColors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── AI analysis card (AI text only — score shown separately above) ────────────

class _IrAiCard extends StatelessWidget {
  final IntelligenceReport report;
  final VoidCallback? onRegenerate;
  final bool isPaid;
  final int remaining;
  final int limit;
  const _IrAiCard({
    required this.report,
    required this.onRegenerate,
    required this.isPaid,
    required this.remaining,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGlow),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IrSectionLabel('Profile Analysis', AppColors.primary),
            Divider(color: AppColors.border, height: 24),

            // Strengths
            _IrSectionLabel('Strengths', AppColors.emerald),
            const SizedBox(height: 8),
            Text(
              report.strengths,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
            const SizedBox(height: 16),

            // Gaps
            _IrSectionLabel('Critical Gaps', AppColors.rose),
            const SizedBox(height: 8),
            Text(
              report.gaps,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.55),
            ),

            if (report.actions.isNotEmpty) ...[
              Divider(color: AppColors.border, height: 28),
              _IrSectionLabel('Strategic Next Actions', AppColors.primary),
              const SizedBox(height: 12),
              ...report.actions.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _IrActionCard(number: e.key + 1, action: e.value),
                ),
              ),
            ],

            const SizedBox(height: 16),
            if (!isPaid) ...[
              Text(
                onRegenerate != null
                    ? '$remaining of $limit reports left this month.'
                    : "You've used your $limit free report this month.",
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 10),
            ],

            // Footer
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 12,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 5),
                Text(
                  'Last updated ${_irAge(report.generatedAt)}',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
                const Spacer(),
                if (onRegenerate != null)
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: onRegenerate,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Regenerate',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: () => showWaitlistDialog(
                        context,
                        featureName: 'Unlimited Intelligence Reports',
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_rounded,
                            size: 13,
                            color: AppColors.gold,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Available next month',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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

// ── Section label ────────────────────────────────────────────────────────────

class _IrSectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _IrSectionLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

// ── Action card ──────────────────────────────────────────────────────────────

class _IrActionCard extends StatelessWidget {
  final int number;
  final IntelligenceAction action;
  const _IrActionCard({required this.number, required this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(80)),
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontSize: 13),
                ),
                if (action.body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    action.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      height: 1.45,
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

// ─── Portfolio button ─────────────────────────────────────────────────────────

class _PortfolioButton extends ConsumerWidget {
  final String uid;
  final UserProfile? profile;
  final List<Subject> subjects;
  final List<Achievement> achievements;
  final List<LeadershipRole> leadership;
  final List<MyCompetition> competitions;

  const _PortfolioButton({
    required this.uid,
    required this.profile,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
  });

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (uid.isEmpty) return;
    try {
      final snap = PortfolioSnapshot(
        name: profile?.name ?? '',
        yearLevel: profile?.yearLevel ?? '',
        interests: profile?.interests ?? [],
        gciScore: profile?.gciScore,
        portfolioPublic: profile?.portfolioPublic ?? true,
        updatedAt: DateTime.now(),
        subjects: subjects
            .map(
              (s) => {
                'name': s.name,
                'code': s.code,
                'score': s.score,
                'maxScore': s.maxScore,
              },
            )
            .toList(),
        achievements: achievements
            .map(
              (a) => {
                'title': a.title,
                'organization': a.organization,
                'description': a.description,
                'level': a.level,
                'date': a.date.millisecondsSinceEpoch,
              },
            )
            .toList(),
        leadership: leadership
            .map(
              (r) => {
                'role': r.role,
                'organization': r.organization,
                'period': r.period,
                'memberCount': r.memberCount,
              },
            )
            .toList(),
        competitions: competitions
            .map(
              (c) => {
                'name': c.name,
                'deadline': c.deadline.millisecondsSinceEpoch,
                'categoryKey': c.categoryKey,
                'isPast': c.isPast,
              },
            )
            .toList(),
      );
      await ref.read(firestoreServiceProvider).publishPortfolio(uid, snap);
    } catch (_) {
      /* publish best-effort */
    }
    if (context.mounted) context.push('/portfolio/$uid');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewCount =
        ref.watch(portfolioViewsProvider).valueOrNull?.length ?? 0;

    return ClickableCursor(
      child: GestureDetector(
        onTap: () => _open(context, ref),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.violet.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.violet.withAlpha(70)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.violet.withAlpha(22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_pin_rounded,
                  color: AppColors.violet,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'My Portfolio',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.violet, fontSize: 14),
                        ),
                        if (viewCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.violet.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.violet.withAlpha(60),
                              ),
                            ),
                            child: Text(
                              '$viewCount view${viewCount == 1 ? '' : 's'}',
                              style: TextStyle(
                                color: AppColors.violet,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'Publish & share your public academic profile.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.violet,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── LOR button ───────────────────────────────────────────────────────────────

class _LorButton extends StatelessWidget {
  final String displayName;
  final UserProfile? profile;
  final List<Subject> subjects;
  final List<Achievement> achievements;
  final List<LeadershipRole> leadership;
  final List<MyCompetition> competitions;

  const _LorButton({
    required this.displayName,
    required this.profile,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _LorSheet(
            displayName: displayName,
            profile: profile,
            subjects: subjects,
            achievements: achievements,
            leadership: leadership,
            competitions: competitions,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.teal.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.teal.withAlpha(70)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.teal.withAlpha(22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.draw_rounded,
                  color: AppColors.teal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Request Letter of Recommendation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.teal,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Drafts a personalised LOR for your teacher to sign.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.add_rounded, color: AppColors.teal, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── LOR request bottom sheet ─────────────────────────────────────────────────

class _LorSheet extends ConsumerStatefulWidget {
  final String displayName;
  final UserProfile? profile;
  final List<Subject> subjects;
  final List<Achievement> achievements;
  final List<LeadershipRole> leadership;
  final List<MyCompetition> competitions;

  const _LorSheet({
    required this.displayName,
    required this.profile,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
  });

  @override
  ConsumerState<_LorSheet> createState() => _LorSheetState();
}

class _LorSheetState extends ConsumerState<_LorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _contextCtrl = TextEditingController();
  final _highlightsCtrl = TextEditingController();

  String? _generatedToken;
  String _phase = 'form'; // 'form' | 'generating' | 'done' | 'error'
  String _streamText = '';
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _contextCtrl.dispose();
    _highlightsCtrl.dispose();
    super.dispose();
  }

  String _genToken() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random.secure();
    return List.generate(32, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  // Whether the user is currently out of free LOR drafts this month,
  // re-derived at call time so a double tap right as the gate flips cannot
  // slip a draft through.
  bool _isGatedNow() {
    final isPaid =
        ref.read(entitlementPlanProvider).valueOrNull == 'strategic';
    if (isPaid) return false;
    final limit = resolveFeatureLimit(
      'lor',
      ref.read(limitsConfigProvider).valueOrNull,
    );
    final used = ref.read(lorUsageCountProvider).valueOrNull ?? 0;
    return remainingSessions(limit: limit, used: used) <= 0;
  }

  Future<void> _submit() async {
    if (_phase == 'generating') return; // guard double taps
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    if (_isGatedNow()) return; // checked again, in case of a stale rebuild

    final token = _genToken();
    setState(() {
      _phase = 'generating';
      _streamText = '';
      _error = null;
    });

    final initial = LorToken(
      token: token,
      uid: uid,
      studentName: widget.displayName,
      teacherName: _nameCtrl.text.trim(),
      teacherEmail: _emailCtrl.text.trim(),
      context: _contextCtrl.text.trim(),
      highlights: _highlightsCtrl.text.trim(),
      status: 'generating',
      createdAt: DateTime.now(),
    );
    await ref.read(firestoreServiceProvider).saveLorToken(initial);
    setState(() => _generatedToken = token);

    try {
      await for (final chunk in LorService.instance.streamLor(
        studentName: widget.displayName,
        yearLevel: widget.profile?.yearLevel ?? '',
        subjects: widget.subjects,
        achievements: widget.achievements,
        leadership: widget.leadership,
        competitions: widget.competitions,
        teacherContext: _contextCtrl.text.trim(),
        highlights: _highlightsCtrl.text.trim(),
      )) {
        if (!mounted) return;
        setState(() => _streamText += chunk);
      }

      final parsed = LorService.parse(_streamText);
      if (parsed == null) throw Exception('Could not parse the generated LOR.');
      final (briefing, draft) = parsed;

      final fs = ref.read(firestoreServiceProvider);
      await fs.updateLorToken(token, {
        'briefingPack': briefing,
        'lorDraft': draft,
        'status': 'pending',
      });
      // Increment the monthly draft counter only after a successful,
      // already-saved draft, so a failed or unparsable generation never
      // costs the user a draft.
      try {
        await fs.incrementUsage(uid, 'lor');
      } catch (e) {
        FirestoreService.logError('incrementUsage(lor)', e);
      }
      if (mounted) setState(() => _phase = 'done');
    } catch (e) {
      await ref.read(firestoreServiceProvider).updateLorToken(token, {
        'status': 'pending',
      });
      if (mounted) {
        setState(() {
          _phase = 'error';
          _error = e.toString();
        });
      }
    }
  }

  void _copyTeacherLink(BuildContext context) {
    if (_generatedToken == null) return;
    const base = 'https://app.academiavault.com';
    Clipboard.setData(
      ClipboardData(text: '$base/teacher-portal/$_generatedToken'),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Teacher link copied.'),
        backgroundColor: AppColors.emerald,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final isPaid =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
    final limit = resolveFeatureLimit(
      'lor',
      ref.watch(limitsConfigProvider).valueOrNull,
    );
    final used = ref.watch(lorUsageCountProvider).valueOrNull ?? 0;
    final remaining = remainingSessions(limit: limit, used: used);
    final isGated = !isPaid && remaining <= 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottom),
      child: SingleChildScrollView(
        child: switch (_phase) {
          'generating' => _buildGenerating(),
          'done' => _buildDone(context),
          'error' => _buildError(context),
          _ when isGated => _buildLimitGate(limit),
          _ => _buildForm(isPaid: isPaid, remaining: remaining, limit: limit),
        },
      ),
    );
  }

  Widget _buildLimitGate(int limit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Icon(Icons.lock_rounded, color: AppColors.gold, size: 26),
        const SizedBox(height: 14),
        Text(
          "You've used your $limit free letter drafts this month.",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Unlimited drafts are part of Strategic, which is planned and '
          'currently waitlist only.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ClickableCursor(
          child: GestureDetector(
            onTap: () => showWaitlistDialog(
              context,
              featureName: 'Unlimited Recommendation Letters',
            ),
            child: Container(
              height: 48,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gold, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Join the Strategic waitlist',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildForm({
    required bool isPaid,
    required int remaining,
    required int limit,
  }) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Request Letter of Recommendation',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Drafts a personalised letter using your Vault data. '
            'You send the link to your teacher.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameCtrl,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: "Teacher's full name",
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            ),
            validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: "Teacher's email (stored for records)",
              prefixIcon: Icon(
                Icons.email_outlined,
                color: AppColors.textMuted,
                size: 18,
              ),
            ),
            validator: (v) {
              if (v?.trim().isEmpty ?? true) return 'Required.';
              if (!v!.contains('@')) return 'Enter a valid email.';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _contextCtrl,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'e.g. "Physics class" or "Robotics Club"',
              prefixIcon: Icon(
                Icons.label_outline_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            ),
            validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _highlightsCtrl,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Specific achievements to highlight (optional)',
              prefixIcon: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(
                  Icons.star_outline_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
              alignLabelWithHint: true,
            ),
          ),
          if (!isPaid) ...[
            const SizedBox(height: 14),
            Text(
              '$remaining of $limit drafts left this month.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.auto_awesome_rounded, size: 16),
            label: const Text(
              'Generate LOR with AI',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerating() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.teal,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Generating your LOR…',
              style: TextStyle(
                color: AppColors.teal,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (_streamText.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            height: 180,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SingleChildScrollView(
              reverse: true,
              child: Text(
                _streamText,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  height: 1.5,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDone(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 40),
        const SizedBox(height: 14),
        Text(
          'LOR Draft Ready',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Send the teacher link below to ${_nameCtrl.text.trim()}. '
          'They\'ll see the briefing pack, the draft, and an approve-and-sign button.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _copyTeacherLink(context),
          icon: const Icon(Icons.link_rounded, size: 16),
          label: const Text(
            'Copy Teacher Link',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Done',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Icon(Icons.error_outline_rounded, color: AppColors.rose, size: 36),
        const SizedBox(height: 12),
        Text(
          'Generation failed',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(
            _error!,
            style: TextStyle(color: AppColors.rose, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 20),
        if (_generatedToken != null) ...[
          Text(
            'A request was saved. You can still send the teacher link.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _copyTeacherLink(context),
            icon: const Icon(Icons.link_rounded, size: 16),
            label: const Text('Copy Teacher Link'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Close',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

// ─── LOR requests section ─────────────────────────────────────────────────────

class _LorRequestsSection extends ConsumerWidget {
  const _LorRequestsSection();

  void _copyLink(BuildContext context, String token) {
    const base = 'https://app.academiavault.com';
    Clipboard.setData(ClipboardData(text: '$base/teacher-portal/$token'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Teacher link copied.'),
        backgroundColor: AppColors.emerald,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokensAsync = ref.watch(lorTokensProvider);
    final tokens = tokensAsync.valueOrNull ?? [];
    if (tokens.isEmpty && !tokensAsync.isLoading) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Letters of Recommendation'),
        if (tokensAsync.isLoading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          )
        else
          ...tokens.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: t.isApproved
                        ? AppColors.emerald.withAlpha(70)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color:
                            (t.isApproved ? AppColors.emerald : AppColors.teal)
                                .withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        t.isApproved
                            ? Icons.verified_rounded
                            : Icons.draw_outlined,
                        size: 18,
                        color: t.isApproved
                            ? AppColors.emerald
                            : AppColors.teal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.teacherName,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(fontSize: 13),
                          ),
                          Text(
                            t.context,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (t.isApproved
                                        ? AppColors.emerald
                                        : AppColors.textMuted)
                                    .withAlpha(20),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            t.isApproved ? '✓ Approved' : 'Pending',
                            style: TextStyle(
                              color: t.isApproved
                                  ? AppColors.emerald
                                  : AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClickableCursor(
                          child: GestureDetector(
                            onTap: () => _copyLink(context, t.token),
                            child: Text(
                              'Copy Link',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Portfolio Analytics section ──────────────────────────────────────────────

class _PortfolioAnalyticsSection extends ConsumerWidget {
  const _PortfolioAnalyticsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewsAsync = ref.watch(portfolioViewsProvider);

    return viewsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (views) {
        final now = DateTime.now();
        final cutoff = now.subtract(const Duration(days: 7));
        final views7d = views.where((v) => v.timestamp.isAfter(cutoff)).length;
        final recent5 = views.take(5).toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.violet.withAlpha(20),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.bar_chart_rounded,
                      color: AppColors.violet,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Portfolio Analytics',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              if (views.isEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'No views yet. Share your portfolio link to get started.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ] else ...[
                const SizedBox(height: 14),
                // Stats tiles
                Row(
                  children: [
                    _AnalyticsTile(
                      label: 'Total Views',
                      value: views.length.toString(),
                      color: AppColors.violet,
                    ),
                    const SizedBox(width: 10),
                    _AnalyticsTile(
                      label: 'Last 7 Days',
                      value: views7d.toString(),
                      color: AppColors.teal,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'RECENT VIEWS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                ...recent5.map((v) => _ViewRow(view: v)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AnalyticsTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AnalyticsTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewRow extends StatelessWidget {
  final PortfolioView view;
  const _ViewRow({required this.view});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM, h:mm a');
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(Icons.visibility_rounded, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Text(
            fmt.format(view.timestamp),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              view.sessionId,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 9,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Strategy Hub screen ──────────────────────────────────────────────────────

class StrategyHubScreen extends ConsumerWidget {
  const StrategyHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final subjectsAsync = ref.watch(subjectsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);
    final leadershipAsync = ref.watch(leadershipProvider);
    final myCompetitionsAsync = ref.watch(myCompetitionsProvider);
    final profile = ref.watch(profileProvider).valueOrNull;

    final subjects = subjectsAsync.valueOrNull ?? [];
    final achievements = achievementsAsync.valueOrNull ?? [];
    final leadership = leadershipAsync.valueOrNull ?? [];

    final displayName = user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : user?.email?.split('@').first ?? 'Student';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            floating: true,
            snap: true,
            toolbarHeight: 64,
            flexibleSpace: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Text(
                    'Strategy Hub',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Header: subtitle + score ─────────────────────────────
                _StrategyHeader(
                  profile: profile,
                  subjects: subjects,
                  achievements: achievements,
                  leadership: leadership,
                  competitions: myCompetitionsAsync.valueOrNull ?? [],
                ),
                const SizedBox(height: 24),

                // ── Achievement Score + Intelligence Report ───────────────
                _IntelligenceReportSection(
                  displayName: displayName,
                  profile: profile,
                  subjects: subjects,
                  achievements: achievements,
                  leadership: leadership,
                  competitions: myCompetitionsAsync.valueOrNull ?? [],
                  onAddSubject: () => _openSubjectSheetFor(context, ref),
                  onAddAchievement: () =>
                      _openAchievementSheetFor(context, ref),
                  onAddLeadership: () => _openLeadershipSheetFor(context, ref),
                ),
                const SizedBox(height: 20),

                // ── GCI card ─────────────────────────────────────────────
                _GciCard(profile: profile),
                const SizedBox(height: 10),

                // ── App-Shield card ───────────────────────────────────────
                const _AppShieldCard(),
                const SizedBox(height: 10),

                // ── University Match card (PRO) ───────────────────────────
                const _UniversityMatchCard(),
                const SizedBox(height: 10),

                // ── Profile Simulator card (PRO) ──────────────────────────
                const _ProfileSimulatorCard(),
                const SizedBox(height: 10),

                // ── Curriculum Guide card ─────────────────────────────────
                const _CurriculumGuideCard(),
                const SizedBox(height: 10),

                // ── Quizzes card ──────────────────────────────────────────
                const _QuizzesCard(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

void _openSubjectSheetFor(BuildContext ctx, WidgetRef ref) {
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SubjectSheet(
      onSave: (s) async {
        final uid = ref.read(currentUidProvider) ?? '';
        try {
          await ref.read(firestoreServiceProvider).addSubject(uid, s);
        } catch (e) {
          FirestoreService.logError('saveSubject', e);
        }
      },
    ),
  );
}

void _openAchievementSheetFor(BuildContext ctx, WidgetRef ref) {
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AchievementSheet(
      onSave: (a) async {
        final uid = ref.read(currentUidProvider) ?? '';
        try {
          await ref.read(firestoreServiceProvider).addAchievement(uid, a);
        } catch (e) {
          FirestoreService.logError('saveAchievement', e);
        }
      },
    ),
  );
}

void _openLeadershipSheetFor(BuildContext ctx, WidgetRef ref) {
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LeadershipSheet(
      onSave: (r) async {
        final uid = ref.read(currentUidProvider) ?? '';
        try {
          await ref.read(firestoreServiceProvider).addLeadershipRole(uid, r);
        } catch (e) {
          FirestoreService.logError('saveRole', e);
        }
      },
    ),
  );
}

// ─── Strategy Hub header ──────────────────────────────────────────────────────

class _StrategyHeader extends StatelessWidget {
  final UserProfile? profile;
  final List<Subject> subjects;
  final List<Achievement> achievements;
  final List<LeadershipRole> leadership;
  final List<MyCompetition> competitions;

  const _StrategyHeader({
    required this.profile,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
  });

  @override
  Widget build(BuildContext context) {
    final result = AchievementScoreCalculator.calculate(
      profile: profile ?? UserProfile.defaults,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
    );
    final col = _irScoreColor(result.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI-powered tools to strengthen your university profile.',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: col.withAlpha(15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: col.withAlpha(60)),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: col, size: 16),
              const SizedBox(width: 8),
              Text(
                'Your Achievement Score: ',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              Text(
                '${result.total}/100',
                style: TextStyle(
                  color: col,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'Tap below to see breakdown',
                style: TextStyle(color: col.withAlpha(160), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Deadlines sheet ──────────────────────────────────────────────────────────

class _DeadlinesSheet extends ConsumerWidget {
  const _DeadlinesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comps = ref.watch(myCompetitionsProvider).valueOrNull ?? [];
    final schols = ref.watch(myScholarshipsProvider).valueOrNull ?? [];

    // Combine and sort upcoming deadlines
    final items = <_DeadlineItem>[
      for (final c in comps)
        if (!c.isPast)
          _DeadlineItem(
            name: c.name,
            subtitle: 'Competition',
            deadline: c.deadline,
          ),
      for (final s in schols)
        if (!s.isPast)
          _DeadlineItem(
            name: s.name,
            subtitle: '${s.provider} · Scholarship',
            deadline: s.deadline,
          ),
    ]..sort((a, b) => a.deadline.compareTo(b.deadline));

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.88,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Upcoming Deadlines',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (items.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGlow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(80),
                          ),
                        ),
                        child: Text(
                          '${items.length}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: AppColors.border),
              // Content
              Expanded(
                child: items.isEmpty
                    ? _DeadlinesEmpty()
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _DeadlineRow(item: items[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DeadlineItem {
  final String name;
  final String subtitle;
  final DateTime deadline;
  const _DeadlineItem({
    required this.name,
    required this.subtitle,
    required this.deadline,
  });
  int get daysUntil => deadline.difference(DateTime.now()).inDays;
}

class _DeadlineRow extends StatelessWidget {
  final _DeadlineItem item;
  const _DeadlineRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final days = item.daysUntil;
    final Color accentColor = days <= 7
        ? AppColors.rose
        : days <= 30
        ? AppColors.amber
        : AppColors.teal;

    final String daysLabel = days <= 0
        ? 'Today'
        : days == 1
        ? '1 day left'
        : '$days days left';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withAlpha(50)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('d MMM yyyy').format(item.deadline),
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(22),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  daysLabel,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeadlinesEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No upcoming deadlines',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Save competitions and scholarships in the Matchmaker to track them here.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Settings sheet ───────────────────────────────────────────────────────────

/// Opens the Settings sheet from anywhere in the app (e.g. from the
/// University Match screen's "set your target university" prompt).
void openSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _SettingsSheet(),
  );
}

// Year and interest data (mirrors onboarding_screen.dart constants)
const _kSettingsYearOptions = [
  'Year 7',
  'Year 8',
  'Year 9',
  'Year 10',
  'Year 11',
  'Year 12',
  'Grade 9',
  'Grade 10',
  'Grade 11',
  'Grade 12',
  'IB Year 1',
  'IB Year 2',
  'A-Level Year 1',
  'A-Level Year 2',
];

const _kSettingsCurriculumOptions = ['QCE', 'A-Level', 'IB', 'AP', 'Other'];

final _kSettingsInterests = [
  (
    key: 'math',
    label: 'Math',
    icon: Icons.functions_rounded,
    color: AppColors.primary,
  ),
  (
    key: 'physics',
    label: 'Physics',
    icon: Icons.science_rounded,
    color: AppColors.teal,
  ),
  (
    key: 'science',
    label: 'Science',
    icon: Icons.biotech_rounded,
    color: AppColors.emerald,
  ),
  (
    key: 'essay',
    label: 'Essay / Humanities',
    icon: Icons.article_rounded,
    color: AppColors.violet,
  ),
  (
    key: 'cs',
    label: 'Computer Science',
    icon: Icons.code_rounded,
    color: AppColors.rose,
  ),
  (
    key: 'arts',
    label: 'Arts',
    icon: Icons.palette_rounded,
    color: AppColors.amber,
  ),
];

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet();

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();
  final _leaderboardNameController = TextEditingController();
  String _yearLevel = 'Year 12';
  String _curriculum = 'QCE';
  Set<String> _interests = {};
  String _primaryGoal = '';
  String _targetUniversity = '';
  bool _portfolioPublic = true;
  bool _leaderboardOptIn = false;
  String? _savedLeaderboardName;
  String? _memberId;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    _leaderboardNameController.dispose();
    super.dispose();
  }

  void _initFromProfile(UserProfile? profile) {
    if (_initialized || profile == null) return;
    _initialized = true;
    _nameController.text = profile.name;
    _schoolController.text = profile.school;
    _yearLevel = profile.yearLevel.isNotEmpty ? profile.yearLevel : 'Year 12';
    _curriculum = profile.curriculum.isNotEmpty ? profile.curriculum : 'QCE';
    _interests = Set<String>.from(profile.interests);
    _primaryGoal = profile.primaryGoal;
    _targetUniversity = profile.targetUniversity;
    _portfolioPublic = profile.portfolioPublic;
    _leaderboardOptIn = profile.leaderboardOptIn;
    _savedLeaderboardName = profile.leaderboardName;
    _leaderboardNameController.text = profile.leaderboardName ?? '';
    _memberId = profile.memberId;
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final rawLeaderboardName = _leaderboardNameController.text.trim();
    if (_leaderboardOptIn) {
      final error = validateLeaderboardName(rawLeaderboardName);
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        return;
      }
    }

    setState(() => _saving = true);
    try {
      final uid = ref.read(currentUidProvider);
      if (uid == null) return;
      final fs = ref.read(firestoreServiceProvider);
      final oldLeaderboardName = _savedLeaderboardName;
      final newLeaderboardName = _leaderboardOptIn ? rawLeaderboardName : null;

      if (_leaderboardOptIn) {
        final nameChanged =
            oldLeaderboardName == null ||
            oldLeaderboardName.toLowerCase() !=
                newLeaderboardName!.toLowerCase();
        if (nameChanged) {
          try {
            await fs.claimLeaderboardName(uid, newLeaderboardName!);
          } on LeaderboardNameTakenException {
            if (mounted) {
              setState(() => _saving = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'That display name is taken. Please choose another.',
                  ),
                  backgroundColor: AppColors.rose,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
            return;
          }
          if (oldLeaderboardName != null && oldLeaderboardName.isNotEmpty) {
            await fs.releaseLeaderboardName(oldLeaderboardName);
          }
        }
      } else if (oldLeaderboardName != null && oldLeaderboardName.isNotEmpty) {
        // Opting out: drop the name claim and remove the public GCI entry
        // immediately rather than waiting for the next GCI screen visit.
        await fs.releaseLeaderboardName(oldLeaderboardName);
        await fs.deleteGciLeaderboardEntry(uid);
      }

      final initials = name
          .split(' ')
          .take(2)
          .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
          .join();
      await fs.saveProfile(
        uid,
        UserProfile(
          name: name,
          school: _schoolController.text.trim(),
          curriculum: _curriculum,
          yearLevel: _yearLevel,
          initials: initials,
          interests: _interests.toList(),
          primaryGoal: _primaryGoal,
          targetUniversity: _targetUniversity,
          portfolioPublic: _portfolioPublic,
          leaderboardName: newLeaderboardName,
          leaderboardOptIn: _leaderboardOptIn,
          memberId: _memberId,
        ),
      );
      // Sync name to Firebase Auth for instant display-name update
      await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      FirestoreService.logError('saveProfile', e);
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not save. Please try again.'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _pickTargetUniversity() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TargetUniversitySheet(
        selected: _targetUniversity.isEmpty ? null : _targetUniversity,
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _targetUniversity = result);
    final uid = ref.read(currentUidProvider);
    final profile = ref.read(profileProvider).valueOrNull;
    if (uid == null || profile == null) return;
    try {
      await ref
          .read(firestoreServiceProvider)
          .saveProfile(
            uid,
            UserProfile(
              name: profile.name,
              school: profile.school,
              curriculum: profile.curriculum,
              yearLevel: profile.yearLevel,
              initials: profile.initials,
              interests: profile.interests,
              primaryGoal: profile.primaryGoal,
              targetUniversity: result,
              portfolioPublic: profile.portfolioPublic,
              gciScore: profile.gciScore,
              gciUpdatedAt: profile.gciUpdatedAt,
              leaderboardName: profile.leaderboardName,
              leaderboardOptIn: profile.leaderboardOptIn,
              memberId: profile.memberId,
            ),
          );
    } catch (e) {
      FirestoreService.logError('saveTargetUniversity', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Could not save target university. Please try again.',
            ),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final uid = ref.read(currentUidProvider);
    await ref.read(themeModeProvider.notifier).setMode(mode, uid: uid);
  }

  Future<void> _setShowMascot(bool value) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref.read(firestoreServiceProvider).setShowMascot(uid, value);
  }

  void _restartTour() {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(guidedTourControllerProvider.notifier).start(defaultTourSteps);
    });
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) context.go('/auth');
  }

  Future<void> _seedDemoData() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    try {
      await seedDemoData(ref.read(firestoreServiceProvider), uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Demo data seeded.'),
            backgroundColor: AppColors.emerald,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not seed demo data: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    _initFromProfile(profile);
    final themeMode = ref.watch(themeModeProvider);
    final isPaidPlan =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.93,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 14),
            child: Row(
              children: [
                Icon(
                  Icons.settings_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  'Settings',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          // Scrollable body
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Upgrade banner ───────────────────────────────────────
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: isPaidPlan
                          ? null
                          : () => showWaitlistDialog(
                              context,
                              featureName: 'Strategic Plan',
                            ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withAlpha(12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.gold.withAlpha(80),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.gold, AppColors.amber],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPaidPlan
                                        ? "You're on the Strategic plan."
                                        : "You're on the Explorer plan.",
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    isPaidPlan
                                        ? 'You have the full strategic intelligence layer.'
                                        : 'Strategic is planned and waitlist only.',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!isPaidPlan)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.gold, AppColors.amber],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Waitlist',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Edit Profile ─────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.person_rounded,
                    label: 'Edit Profile',
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),

                  // Display name
                  _FieldLabel('Display Name'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Alex Johnson',
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // School name
                  _FieldLabel('School Name'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _schoolController,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Brisbane State High School',
                      prefixIcon: Icon(
                        Icons.school_outlined,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // School year
                  _FieldLabel('School Year'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _kSettingsYearOptions.map((y) {
                      final sel = y == _yearLevel;
                      return ClickableCursor(
                        child: GestureDetector(
                          onTap: () => setState(() => _yearLevel = y),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primaryGlow
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: sel ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              y,
                              style: TextStyle(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: sel
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Curriculum
                  _FieldLabel('Curriculum'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _kSettingsCurriculumOptions.map((c) {
                      final sel = c == _curriculum;
                      return ClickableCursor(
                        child: GestureDetector(
                          onTap: () => setState(() => _curriculum = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primaryGlow
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: sel ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              c,
                              style: TextStyle(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: sel
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Interests
                  _FieldLabel('Interests'),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.3,
                    children: _kSettingsInterests.map((cat) {
                      final sel = _interests.contains(cat.key);
                      return ClickableCursor(
                        child: GestureDetector(
                          onTap: () => setState(
                            () => sel
                                ? _interests.remove(cat.key)
                                : _interests.add(cat.key),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            decoration: BoxDecoration(
                              color: sel
                                  ? cat.color.withAlpha(22)
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: sel
                                    ? cat.color.withAlpha(160)
                                    : AppColors.border,
                                width: sel ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  cat.icon,
                                  size: 20,
                                  color: sel ? cat.color : AppColors.textMuted,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  cat.label,
                                  style: TextStyle(
                                    color: sel
                                        ? cat.color
                                        : AppColors.textSecondary,
                                    fontSize: 10,
                                    fontWeight: sel
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Target university
                  _FieldLabel('Target University'),
                  const SizedBox(height: 8),
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: _pickTargetUniversity,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: AppColors.textMuted,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _targetUniversity.isEmpty
                                    ? 'Not set'
                                    : _targetUniversity,
                                style: TextStyle(
                                  color: _targetUniversity.isEmpty
                                      ? AppColors.textMuted
                                      : AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Save Changes button
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: _saving ? null : _save,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        height: 50,
                        decoration: BoxDecoration(
                          color: _saving
                              ? AppColors.primary.withAlpha(120)
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Portfolio ────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.person_pin_rounded,
                    label: 'Portfolio',
                    color: AppColors.violet,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Public Portfolio',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Allow anyone with the link to view your profile.',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _portfolioPublic,
                          onChanged: (v) =>
                              setState(() => _portfolioPublic = v),
                          activeThumbColor: AppColors.violet,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Leaderboards ─────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.leaderboard_rounded,
                    label: 'Leaderboards',
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Appear on leaderboards',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Show your chosen name on the GCI and Study '
                                'Battle leaderboards.',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _leaderboardOptIn,
                          onChanged: (v) =>
                              setState(() => _leaderboardOptIn = v),
                          activeThumbColor: AppColors.gold,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ),
                  if (_leaderboardOptIn) ...[
                    const SizedBox(height: 16),
                    _FieldLabel('Display Name'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _leaderboardNameController,
                      maxLength: 16,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'e.g. QuizWiz_42',
                        prefixIcon: Icon(
                          Icons.badge_outlined,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                      ),
                    ),
                    Text(
                      'Pick a name that is not your real name. Other '
                      'students will see it.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Theme ────────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.palette_rounded,
                    label: 'Theme',
                    color: AppColors.violet,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeModeOption(
                          label: 'Dark',
                          icon: Icons.dark_mode_rounded,
                          selected: themeMode == ThemeMode.dark,
                          onTap: () => _setThemeMode(ThemeMode.dark),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ThemeModeOption(
                          label: 'Light',
                          icon: Icons.light_mode_rounded,
                          selected: themeMode == ThemeMode.light,
                          onTap: () => _setThemeMode(ThemeMode.light),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Assistant ────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.auto_awesome_rounded,
                    label: 'Assistant',
                    color: AppColors.teal,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Show Mascot Assistant',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Show Vault, the floating helper, around the app.',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: profile?.showMascot ?? true,
                          onChanged: (v) => _setShowMascot(v),
                          activeThumbColor: AppColors.teal,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: _restartTour,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.teal.withAlpha(12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.teal.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.replay_rounded,
                              color: AppColors.teal,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Restart Tour',
                              style: TextStyle(
                                color: AppColors.teal,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Badges ───────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.military_tech_rounded,
                    label: 'Badges',
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: kGamificationBadges.map((b) {
                      final earned =
                          profile?.earnedBadges.contains(b.id) ?? false;
                      final tint = earned
                          ? AppColors.gold
                          : AppColors.textMuted;
                      return Container(
                        width: 104,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: earned
                                ? AppColors.gold.withAlpha(70)
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              b.icon,
                              size: 22,
                              color: tint.withAlpha(earned ? 255 : 120),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              b.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: earned
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Privacy ──────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.privacy_tip_rounded,
                    label: 'Privacy',
                    color: AppColors.teal,
                  ),
                  const SizedBox(height: 16),
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: () => showCookiePreferencesSheet(context),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.teal.withAlpha(12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.teal.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cookie_outlined,
                              color: AppColors.teal,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Cookie Preferences',
                              style: TextStyle(
                                color: AppColors.teal,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (kDebugMode) ...[
                    const SizedBox(height: 28),
                    Divider(color: AppColors.border),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(
                      icon: Icons.bug_report_rounded,
                      label: 'Developer',
                      color: AppColors.amber,
                    ),
                    const SizedBox(height: 16),
                    ClickableCursor(
                      child: GestureDetector(
                        onTap: _seedDemoData,
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.amber.withAlpha(12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.amber.withAlpha(80),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: AppColors.amber,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Seed Demo Data',
                                style: TextStyle(
                                  color: AppColors.amber,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),

                  // ── Account ──────────────────────────────────────────────
                  _SettingsSectionHeader(
                    icon: Icons.manage_accounts_rounded,
                    label: 'Account',
                    color: AppColors.rose,
                  ),
                  const SizedBox(height: 16),
                  if (_memberId != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _memberId!,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          ClickableCursor(
                            child: GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: _memberId!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Member ID copied.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                );
                              },
                              child: Icon(
                                Icons.copy_rounded,
                                color: AppColors.textMuted,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your AcademiaVault member ID. Share it only when someone official asks for it.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: _signOut,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.rose.withAlpha(12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.rose.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.logout_rounded,
                              color: AppColors.rose,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Sign Out',
                              style: TextStyle(
                                color: AppColors.rose,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Target university sheet ───────────────────────────────────────────────────

class _TargetUniversitySheet extends StatelessWidget {
  final String? selected;
  const _TargetUniversitySheet({this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.88,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Icon(Icons.flag_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 10),
              Text(
                'Target University',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: UniversityPicker(
              selected: selected,
              onSelect: (name) => Navigator.of(context).pop(name),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SettingsSectionHeader({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withAlpha(22),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _ThemeModeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeModeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: selected ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.violet.withAlpha(22)
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.violet : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.violet : AppColors.textMuted,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
