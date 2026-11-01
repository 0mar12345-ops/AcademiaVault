import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../widgets/gamification_sync.dart';
import '../../widgets/glass_card.dart';

// null = "All", 'for_you' = personalised, otherwise a CompetitionCategory.name string.
final _activeFilterProvider = StateProvider<String?>((ref) => 'for_you');
final _showPastProvider = StateProvider<bool>((ref) => false);

/// Normalises an interest string that may be a raw key ('cs') or an onboarding
/// label ('Computer Science', 'Essay / Humanities') to a canonical categoryKey.
String _normaliseInterest(String s) {
  final lower = s.toLowerCase().trim();
  if (lower == 'cs' || lower.contains('computer')) return 'computerScience';
  if (lower == 'humanities') return 'humanities';
  if (lower == 'visualarts') return 'visualArts';
  if (lower.contains('essay') || lower.contains('humanit')) return 'essay';
  if (lower == 'arts' || lower == 'art' || lower.contains('art')) return 'arts';
  if (lower.contains('physic')) return 'physics';
  if (lower.contains('science')) return 'science';
  if (lower.contains('math')) return 'math';
  if (lower.contains('business') ||
      lower.contains('finance') ||
      lower.contains('econom')) {
    return 'business';
  }
  return lower;
}

Future<void> _launchCompetitionUrl(String? url) async {
  if (url == null) return;
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<bool> _confirmRegister(
  BuildContext context,
  String competitionName,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.border),
          ),
          title: Text(
            'Register for competition',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Register for $competitionName? This will open the official '
            'registration page and save it to your Vault.',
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
                'Confirm',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ) ??
      false;
}

class MatchmakerScreen extends ConsumerWidget {
  const MatchmakerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final competitions = ref.watch(competitionsProvider);
    final activeFilter = ref.watch(_activeFilterProvider);
    final showPast = ref.watch(_showPastProvider);
    final interests = ref.watch(profileProvider).valueOrNull?.interests ?? [];

    // Normalise stored interest strings (handles both raw keys and onboarding labels).
    final normalisedInterests = interests.map(_normaliseInterest).toSet();

    final filtered = switch (activeFilter) {
      null => competitions,
      'for_you' => () {
        if (normalisedInterests.isEmpty) return competitions;
        final matched = competitions
            .where((c) => normalisedInterests.contains(c.categoryKey))
            .toList();
        // Fallback to all competitions when no interests match any entry.
        return matched.isEmpty ? competitions : matched;
      }(),
      final key =>
        competitions
            .where((c) => c.category.name == key || c.categoryKey == key)
            .toList(),
    };

    // Split active (not past) from expired (past). Expired appear in a
    // collapsible section at the bottom so they don't pollute the main list.
    final activeFiltered = filtered
        .where((c) => c.status != CompetitionStatus.completed)
        .toList();
    final expiredFiltered = filtered
        .where((c) => c.status == CompetitionStatus.completed)
        .toList();

    final openCount = competitions
        .where(
          (c) =>
              c.status == CompetitionStatus.open ||
              c.status == CompetitionStatus.closingSoon,
        )
        .length;

    // Total item count: active cards + optional past section header + past cards.
    final pastRows = showPast ? expiredFiltered.length : 0;
    final hasPast = expiredFiltered.isNotEmpty;
    final totalItems = activeFiltered.length + (hasPast ? 1 + pastRows : 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(openCount: openCount),
          _FilterRow(selected: activeFilter),
          Expanded(
            child: totalItems == 0
                ? const _EmptyFiltersState()
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              itemCount: totalItems,
              itemBuilder: (context, index) {
                // Active competition cards
                if (index < activeFiltered.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CompetitionCard(competition: activeFiltered[index]),
                  );
                }

                // Past section header / rows
                final pastIndex = index - activeFiltered.length;

                if (pastIndex == 0) {
                  return Padding(
                    padding: EdgeInsets.only(
                      top: activeFiltered.isNotEmpty ? 8 : 0,
                      bottom: 4,
                    ),
                    child: _PastSectionHeader(count: expiredFiltered.length),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CompetitionCard(
                    competition: expiredFiltered[pastIndex - 1],
                    isExpired: true,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Past section header ──────────────────────────────────────────────────────

class _PastSectionHeader extends ConsumerWidget {
  final int count;
  const _PastSectionHeader({required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = ref.watch(_showPastProvider);
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => ref.read(_showPastProvider.notifier).state = !isExpanded,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Text(
                'Past Competitions ($count)',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty filters state ──────────────────────────────────────────────────────
// competitionsProvider is a plain synchronous Provider over a curated static
// list (see providers.dart), so it's never "loading" — the only way this
// screen shows nothing is a filter combination that matches zero entries.

class _EmptyFiltersState extends ConsumerWidget {
  const _EmptyFiltersState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 28,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No competitions match your filters',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try a different category, or reset filters to see everything.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ClickableCursor(
              child: GestureDetector(
                onTap: () {
                  ref.read(_activeFilterProvider.notifier).state = 'for_you';
                  ref.read(_showPastProvider.notifier).state = false;
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withAlpha(90)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Reset Filters',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int openCount;

  const _Header({required this.openCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Strategic Matchmaker',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.emerald.withAlpha(70)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: AppColors.emerald),
                    const SizedBox(width: 6),
                    Text(
                      '$openCount competitions open',
                      style: TextStyle(
                        color: AppColors.emerald,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '· Global deadlines tracked',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends ConsumerWidget {
  final String? selected;

  const _FilterRow({this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void set(String? v) => ref.read(_activeFilterProvider.notifier).state = v;

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterChip(
            label: 'For You',
            icon: Icons.auto_awesome_rounded,
            isSelected: selected == 'for_you',
            onTap: () => set('for_you'),
            color: AppColors.primary,
          ),
          _FilterChip(
            label: 'All',
            isSelected: selected == null,
            onTap: () => set(null),
            color: AppColors.textPrimary,
          ),
          ...[
            (CompetitionCategory.math, 'Math', AppColors.primary),
            (CompetitionCategory.physics, 'Physics', AppColors.teal),
            (CompetitionCategory.essay, 'Essay', AppColors.violet),
            (CompetitionCategory.science, 'Science', AppColors.emerald),
            (CompetitionCategory.cs, 'CS', AppColors.rose),
            (CompetitionCategory.business, 'Business', AppColors.amber),
          ].map(
            (t) => _FilterChip(
              label: t.$2,
              isSelected: selected == t.$1.name,
              onTap: () => set(t.$1.name),
              color: t.$3,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withAlpha(30) : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color.withAlpha(100) : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: isSelected ? color : AppColors.textMuted,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompetitionCard extends ConsumerWidget {
  final Competition competition;
  final bool isExpired;

  const _CompetitionCard({required this.competition, this.isExpired = false});

  Color get _accentColor => switch (competition.category) {
    CompetitionCategory.math => AppColors.primary,
    CompetitionCategory.physics => AppColors.teal,
    CompetitionCategory.essay => AppColors.violet,
    CompetitionCategory.science => AppColors.emerald,
    CompetitionCategory.cs => AppColors.rose,
    CompetitionCategory.business => AppColors.amber,
    CompetitionCategory.general => AppColors.textSecondary,
  };

  IconData get _categoryIcon => switch (competition.category) {
    CompetitionCategory.math => Icons.functions_rounded,
    CompetitionCategory.physics => Icons.science_rounded,
    CompetitionCategory.essay => Icons.edit_document,
    CompetitionCategory.science => Icons.biotech_rounded,
    CompetitionCategory.cs => Icons.code_rounded,
    CompetitionCategory.business => Icons.trending_up_rounded,
    CompetitionCategory.general => Icons.star_rounded,
  };

  String get _categoryLabel => switch (competition.category) {
    CompetitionCategory.math => 'Math',
    CompetitionCategory.physics => 'Physics',
    CompetitionCategory.essay => 'Essay',
    CompetitionCategory.science => 'Science',
    CompetitionCategory.cs => 'CS',
    CompetitionCategory.business => 'Business',
    CompetitionCategory.general => 'General',
  };

  (String, Color) get _statusInfo => switch (competition.status) {
    CompetitionStatus.open => ('OPEN', AppColors.emerald),
    CompetitionStatus.closingSoon => ('CLOSING SOON', AppColors.amber),
    CompetitionStatus.upcoming => ('UPCOMING', AppColors.teal),
    CompetitionStatus.closed => ('CLOSED', AppColors.textMuted),
    CompetitionStatus.completed => ('PAST', AppColors.textMuted),
  };

  void _toggle(BuildContext context, WidgetRef ref, bool isRegistered) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final fs = ref.read(firestoreServiceProvider);
    if (isRegistered) {
      fs.removeMyCompetition(uid, competition.name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${competition.name} removed from My Competitions'),
          backgroundColor: AppColors.surfaceBright,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      final isFirst =
          ref.read(myCompetitionsProvider).valueOrNull?.isEmpty ?? true;
      fs.saveMyCompetition(
        uid,
        MyCompetition(
          name: competition.name,
          deadline: competition.competitionDate,
          url: competition.url,
          categoryKey: competition.category.name,
          savedAt: DateTime.now(),
        ),
      );
      fs.addXp(uid, Gamification.xpPerCompetition);
      maybeAwardBonusXp(fs, uid);
      if (isFirst) {
        showCelebrationToast(
          'First competition saved!',
          icon: Icons.emoji_events_rounded,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ ${competition.name} added to My Competitions'),
            backgroundColor: AppColors.emerald,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _openDetails(BuildContext context, WidgetRef ref, bool isRegistered) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _CompetitionDetailSheet(
        competition: competition,
        isRegistered: isRegistered,
        accentColor: _accentColor,
        categoryLabel: _categoryLabel,
        isExpired: isExpired,
        onToggleRegistration: isExpired
            ? null
            : () async {
                if (!isRegistered) {
                  final confirmed = await _confirmRegister(
                    context,
                    competition.name,
                  );
                  if (!confirmed) return;
                  if (!context.mounted || !ctx.mounted) return;
                }
                _toggle(context, ref, isRegistered);
                Navigator.of(ctx).pop();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registeredSet = ref.watch(registeredCompetitionsProvider);
    final isRegistered = registeredSet.contains(competition.name);
    final fmt = DateFormat('d MMM yyyy');
    final (statusLabel, statusColor) = _statusInfo;
    final daysUntil = competition.competitionDate
        .difference(DateTime.now())
        .inDays;

    final card = GlowCard(
      glowColor: isExpired ? Colors.transparent : _accentColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _accentColor.withAlpha(isExpired ? 15 : 25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _categoryIcon,
                  size: 20,
                  color: _accentColor.withAlpha(isExpired ? 120 : 255),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      competition.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isExpired ? AppColors.textMuted : null,
                      ),
                    ),
                    Text(
                      competition.organizer,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withAlpha(80)),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (isRegistered) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '✓ REGISTERED',
                        style: TextStyle(
                          color: AppColors.emerald,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            competition.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _DateInfo(
                  icon: Icons.event_rounded,
                  label: 'Competition',
                  value: fmt.format(competition.competitionDate),
                  color: isExpired ? AppColors.textMuted : _accentColor,
                ),
                if (competition.registrationDeadline != null) ...[
                  Container(
                    width: 1,
                    height: 30,
                    color: AppColors.border,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  _DateInfo(
                    icon: Icons.how_to_reg_rounded,
                    label: 'Reg. Deadline',
                    value: fmt.format(competition.registrationDeadline!),
                    color: competition.status == CompetitionStatus.closingSoon
                        ? AppColors.amber
                        : AppColors.textSecondary,
                  ),
                ],
                const Spacer(),
                if (!isExpired)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        daysUntil > 0 ? '$daysUntil days' : 'Today',
                        style: TextStyle(
                          color: daysUntil < 14
                              ? AppColors.amber
                              : AppColors.teal,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'until event',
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
          if (competition.prize != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  size: 13,
                  color: AppColors.gold,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    competition.prize!,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (competition.difficulty.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  CategoryBadge(
                    label: competition.difficulty,
                    color: _accentColor,
                  ),
                ],
              ],
            ),
          ],
          // ── Action row ──────────────────────────────────────────────────────
          if (isExpired) ...[
            const SizedBox(height: 14),
            ClickableCursor(
              child: GestureDetector(
                onTap: () => _openDetails(context, ref, isRegistered),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBright,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'View Details',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ] else if (competition.status == CompetitionStatus.open ||
              competition.status == CompetitionStatus.closingSoon ||
              competition.status == CompetitionStatus.upcoming) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: () => _openDetails(context, ref, isRegistered),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBright,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'View Details',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: () async {
                        if (!isRegistered) {
                          final confirmed = await _confirmRegister(
                            context,
                            competition.name,
                          );
                          if (!confirmed) return;
                          if (!context.mounted) return;
                        }
                        _toggle(context, ref, isRegistered);
                        if (!isRegistered) {
                          _launchCompetitionUrl(competition.url);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isRegistered
                              ? AppColors.emerald.withAlpha(25)
                              : _accentColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isRegistered
                                ? AppColors.emerald.withAlpha(80)
                                : _accentColor.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isRegistered ? 'Registered ✓' : 'Register Now',
                              style: TextStyle(
                                color: isRegistered
                                    ? AppColors.emerald
                                    : _accentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isRegistered) ...[
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () =>
                                    _launchCompetitionUrl(competition.url),
                                child: Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (!isExpired) return card;
    return Opacity(opacity: 0.6, child: card);
  }
}

class _DateInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DateInfo({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 11, color: color.withAlpha(180)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─── Detail Modal ─────────────────────────────────────────────────────────────

class _CompetitionDetailSheet extends StatelessWidget {
  final Competition competition;
  final bool isRegistered;
  final Color accentColor;
  final String categoryLabel;
  final bool isExpired;
  final VoidCallback? onToggleRegistration;

  const _CompetitionDetailSheet({
    required this.competition,
    required this.isRegistered,
    required this.accentColor,
    required this.categoryLabel,
    required this.isExpired,
    required this.onToggleRegistration,
  });

  List<String> get _prepTips => switch (competition.category) {
    CompetitionCategory.math => [
      'Work through previous IYMC/AMC papers to understand question style.',
      'Strengthen number theory: divisibility, modular arithmetic, Diophantine equations.',
      'Practice proof-writing. Clarity and rigour are scored separately from correctness.',
      'Time yourself: aim for 80% completion in 70% of the allotted time.',
    ],
    CompetitionCategory.physics => [
      'Master dimensional analysis. Verify every formula before computing.',
      'Revise all conservation laws and their conditions of applicability.',
      'Practice derivations from first principles, not memorised results.',
      "Review past IPhyC/BPhO papers and note the examiner's style.",
    ],
    CompetitionCategory.essay => [
      'Read previous prize-winning essays from the John Locke Institute website.',
      'Choose a question in your strongest subject. Depth beats breadth.',
      'Anchor your argument in a named philosophical tradition (Kant, Mill, Rawls).',
      'Submit a draft to a trusted teacher or mentor at least two weeks before deadline.',
    ],
    CompetitionCategory.science => [
      'Review cell biology, genetics, evolution, and ecology systematically.',
      'Past USABO and BioOlympiad papers are the gold standard for prep.',
      'Focus on experimental design and data interpretation questions.',
      'Practice explaining complex processes in simple, precise language.',
    ],
    CompetitionCategory.business => [
      'Study the case company\'s industry, competitors, and recent news before starting.',
      'Structure your pitch with a clear problem statement, root-cause analysis, and recommendation.',
      'Quantify your solution. Show projected revenue impact, cost, or market share.',
      'Anticipate objections and prepare 1-2 slide rebuttals for the Q&A round.',
    ],
    CompetitionCategory.cs || CompetitionCategory.general => [
      'Identify the core skills tested and build a structured study plan.',
      'Find or create a peer study group for accountability.',
      'Use the official syllabus or past papers as your primary guide.',
      'Review your weakest topics first, then consolidate your strengths.',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy');
    final daysUntil = competition.competitionDate
        .difference(DateTime.now())
        .inDays;

    final IconData headerIcon = switch (competition.category) {
      CompetitionCategory.math => Icons.functions_rounded,
      CompetitionCategory.physics => Icons.science_rounded,
      CompetitionCategory.essay => Icons.edit_document,
      CompetitionCategory.science => Icons.biotech_rounded,
      CompetitionCategory.cs => Icons.code_rounded,
      CompetitionCategory.business => Icons.trending_up_rounded,
      CompetitionCategory.general => Icons.star_rounded,
    };

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: accentColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor.withAlpha(60),
                            ),
                          ),
                          child: Icon(headerIcon, size: 24, color: accentColor),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                competition.name,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              Text(
                                competition.organizer,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        CategoryBadge(label: categoryLabel, color: accentColor),
                        const SizedBox(width: 8),
                        if (competition.difficulty.isNotEmpty)
                          CategoryBadge(
                            label: competition.difficulty,
                            color: AppColors.textSecondary,
                          ),
                        if (isExpired) ...[
                          const SizedBox(width: 8),
                          CategoryBadge(
                            label: 'PAST',
                            color: AppColors.textMuted,
                          ),
                        ],
                        const Spacer(),
                        if (isRegistered)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.emerald.withAlpha(60),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 12,
                                  color: AppColors.emerald,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Registered',
                                  style: TextStyle(
                                    color: AppColors.emerald,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Visit official website
                    ClickableCursor(
                      child: GestureDetector(
                        onTap: () => _launchCompetitionUrl(competition.url),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: accentColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accentColor.withAlpha(80),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Visit Official Website →',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Description
                    _SheetSection(
                      title: 'About',
                      child: Text(
                        competition.description,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Dates
                    _SheetSection(
                      title: 'Key Dates',
                      child: Column(
                        children: [
                          _SheetDateRow(
                            icon: Icons.event_rounded,
                            label: 'Competition Date',
                            value: fmt.format(competition.competitionDate),
                            sub: daysUntil > 0
                                ? '$daysUntil days away'
                                : 'Today',
                            color: accentColor,
                          ),
                          if (competition.registrationDeadline != null) ...[
                            const SizedBox(height: 10),
                            _SheetDateRow(
                              icon: Icons.how_to_reg_rounded,
                              label: 'Registration Deadline',
                              value: fmt.format(
                                competition.registrationDeadline!,
                              ),
                              sub:
                                  competition.status ==
                                      CompetitionStatus.closingSoon
                                  ? '⚠ Closing soon'
                                  : null,
                              color:
                                  competition.status ==
                                      CompetitionStatus.closingSoon
                                  ? AppColors.amber
                                  : AppColors.textSecondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (competition.prize != null) ...[
                      const SizedBox(height: 20),
                      _SheetSection(
                        title: 'Prize & Recognition',
                        child: Row(
                          children: [
                            Icon(
                              Icons.emoji_events_rounded,
                              size: 16,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                competition.prize!,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Prep tips
                    _SheetSection(
                      title: 'How to Prepare',
                      child: Column(
                        children: _prepTips
                            .map(
                              (tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      margin: const EdgeInsets.only(
                                        top: 6,
                                        right: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        tip,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // CTA — hidden for expired competitions
                    if (!isExpired && onToggleRegistration != null)
                      ClickableCursor(
                        child: GestureDetector(
                          onTap: onToggleRegistration,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isRegistered
                                  ? AppColors.rose.withAlpha(25)
                                  : accentColor.withAlpha(30),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isRegistered
                                    ? AppColors.rose.withAlpha(80)
                                    : accentColor.withAlpha(80),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              isRegistered
                                  ? 'Cancel Registration'
                                  : 'Register for this Competition',
                              style: TextStyle(
                                color: isRegistered
                                    ? AppColors.rose
                                    : accentColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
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
      },
    );
  }
}

class _SheetSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _SheetSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _SheetDateRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? sub;
  final Color color;

  const _SheetDateRow({
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
