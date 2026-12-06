import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../data/scholarships_data.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';

final _scholarshipFilterProvider = StateProvider<String?>((ref) => null);
final _showPastScholarshipsProvider = StateProvider<bool>((ref) => false);

class ScholarshipsScreen extends ConsumerWidget {
  const ScholarshipsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scholarships = ref.watch(scholarshipsProvider);
    final activeFilter = ref.watch(_scholarshipFilterProvider);
    final showPast = ref.watch(_showPastScholarshipsProvider);

    final filtered = switch (activeFilter) {
      null => scholarships,
      'uae' =>
        scholarships.where((s) => s.region.toUpperCase() == 'UAE').toList(),
      'uk' =>
        scholarships.where((s) => s.region.toUpperCase() == 'UK').toList(),
      'usa' =>
        scholarships.where((s) => s.region.toUpperCase() == 'USA').toList(),
      'global' =>
        scholarships.where((s) => s.region.toLowerCase() == 'global').toList(),
      'merit' => scholarships.where((s) => s.category == 'merit').toList(),
      'need' => scholarships.where((s) => s.category == 'need').toList(),
      _ => scholarships,
    };

    final activeFiltered = filtered.where((s) => !s.isPast).toList();
    final expiredFiltered = filtered.where((s) => s.isPast).toList();

    final openCount = scholarships.where((s) => !s.isPast).length;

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
                ? _emptyState(context, activeFilter)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    itemCount: totalItems,
                    itemBuilder: (context, index) {
                      if (index < activeFiltered.length) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ScholarshipCard(
                            scholarship: activeFiltered[index],
                          ),
                        );
                      }

                      final pastIndex = index - activeFiltered.length;

                      if (pastIndex == 0) {
                        return Padding(
                          padding: EdgeInsets.only(
                            top: activeFiltered.isNotEmpty ? 8 : 0,
                            bottom: 4,
                          ),
                          child: _PastSectionHeader(
                            count: expiredFiltered.length,
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ScholarshipCard(
                          scholarship: expiredFiltered[pastIndex - 1],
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

  Widget _emptyState(BuildContext context, String? filter) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_outlined, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 14),
            Text(
              filter == null
                  ? 'No scholarships found'
                  : 'No scholarships in this category',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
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
    final isExpanded = ref.watch(_showPastScholarshipsProvider);
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => ref.read(_showPastScholarshipsProvider.notifier).state =
            !isExpanded,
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
                'Past Scholarships ($count)',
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

// ─── Header ───────────────────────────────────────────────────────────────────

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
            'Scholarship Finder',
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
                      '$openCount open',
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
                '· Curated for international students, with links to official pages',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Filter row ───────────────────────────────────────────────────────────────

class _FilterRow extends ConsumerWidget {
  final String? selected;
  const _FilterRow({this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void set(String? v) =>
        ref.read(_scholarshipFilterProvider.notifier).state = v;

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterChip(
            label: 'All',
            isSelected: selected == null,
            onTap: () => set(null),
            color: AppColors.textPrimary,
          ),
          ...[
            ('uae', 'UAE', AppColors.amber),
            ('uk', 'UK', AppColors.violet),
            ('usa', 'USA', AppColors.primary),
            ('global', 'Global', AppColors.teal),
            ('merit', 'Merit-Based', AppColors.emerald),
            ('need', 'Need-Based', AppColors.rose),
          ].map(
            (t) => _FilterChip(
              label: t.$2,
              isSelected: selected == t.$1,
              onTap: () => set(t.$1),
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
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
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
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Scholarship card ─────────────────────────────────────────────────────────

class _ScholarshipCard extends ConsumerWidget {
  final ScholarshipEntry scholarship;
  final bool isExpired;

  const _ScholarshipCard({required this.scholarship, this.isExpired = false});

  Color get _accentColor => switch (scholarship.category) {
    'merit' => AppColors.amber,
    'need' => AppColors.violet,
    'exchange' => AppColors.teal,
    _ => AppColors.primary,
  };

  IconData get _categoryIcon => switch (scholarship.category) {
    'merit' => Icons.emoji_events_rounded,
    'need' => Icons.favorite_rounded,
    'exchange' => Icons.flight_rounded,
    _ => Icons.school_rounded,
  };

  String get _categoryLabel => switch (scholarship.category) {
    'merit' => 'Merit-Based',
    'need' => 'Need-Based',
    'exchange' => 'Exchange',
    _ => 'Scholarship',
  };

  (String, Color) get _statusInfo {
    if (isExpired) return ('CLOSED', AppColors.textMuted);
    if (scholarship.isClosing) return ('CLOSING SOON', AppColors.amber);
    return ('OPEN', AppColors.emerald);
  }

  void _toggle(BuildContext context, WidgetRef ref, bool isSaved) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final fs = ref.read(firestoreServiceProvider);
    if (isSaved) {
      fs.removeMyScholarship(uid, scholarship.name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${scholarship.name} removed from My Scholarships'),
          backgroundColor: AppColors.surfaceBright,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      fs.saveMyScholarship(
        uid,
        MyScholarship(
          name: scholarship.name,
          provider: scholarship.provider,
          deadline: scholarship.deadline,
          url: scholarship.url,
          region: scholarship.region,
          category: scholarship.category,
          savedAt: DateTime.now(),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ ${scholarship.name} saved to My Scholarships'),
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

  void _openDetails(BuildContext context, WidgetRef ref, bool isSaved) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _ScholarshipDetailSheet(
        scholarship: scholarship,
        isSaved: isSaved,
        accentColor: _accentColor,
        categoryLabel: _categoryLabel,
        isExpired: isExpired,
        onToggleSave: isExpired
            ? null
            : () {
                _toggle(context, ref, isSaved);
                Navigator.of(ctx).pop();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedNames = ref.watch(savedScholarshipNamesProvider);
    final isSaved = savedNames.contains(scholarship.name);
    final fmt = DateFormat('d MMM yyyy');
    final daysUntil = scholarship.daysUntil;
    final (statusLabel, statusColor) = _statusInfo;

    final card = GlowCard(
      glowColor: isExpired ? Colors.transparent : _accentColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ───────────────────────────────────────────────────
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
                  color: _accentColor.withAlpha(isExpired ? 100 : 255),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scholarship.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isExpired ? AppColors.textMuted : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      scholarship.provider,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                  if (isSaved) ...[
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
                        '✓ SAVED',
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

          // ── Amount highlight ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _accentColor.withAlpha(isExpired ? 10 : 20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _accentColor.withAlpha(isExpired ? 30 : 60),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.attach_money_rounded,
                  size: 14,
                  color: _accentColor.withAlpha(isExpired ? 100 : 200),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    scholarship.amount,
                    style: TextStyle(
                      color: isExpired ? AppColors.textMuted : _accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Description ──────────────────────────────────────────────────
          Text(
            scholarship.description,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),

          // ── Deadline row ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_rounded,
                          size: 11,
                          color:
                              (isExpired ? AppColors.textMuted : _accentColor)
                                  .withAlpha(180),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Deadline',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmt.format(scholarship.deadline),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (!isExpired)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        daysUntil > 0 ? '$daysUntil days' : 'Today',
                        style: TextStyle(
                          color: daysUntil < 30
                              ? AppColors.amber
                              : AppColors.teal,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'remaining',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Next date to be confirmed',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const SizedBox(width: 10),
                CategoryBadge(
                  label: scholarship.region,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),

          // ── Action row ───────────────────────────────────────────────────
          if (isExpired) ...[
            const SizedBox(height: 14),
            ClickableCursor(
              child: GestureDetector(
                onTap: () => _openDetails(context, ref, isSaved),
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
          ] else ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClickableCursor(
                    child: GestureDetector(
                      onTap: () => _openDetails(context, ref, isSaved),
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
                      onTap: () => _toggle(context, ref, isSaved),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSaved
                              ? AppColors.emerald.withAlpha(25)
                              : _accentColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSaved
                                ? AppColors.emerald.withAlpha(80)
                                : _accentColor.withAlpha(80),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          isSaved ? 'Saved ✓' : 'Save to Vault',
                          style: TextStyle(
                            color: isSaved ? AppColors.emerald : _accentColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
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

// ─── Detail sheet ─────────────────────────────────────────────────────────────

class _ScholarshipDetailSheet extends StatelessWidget {
  final ScholarshipEntry scholarship;
  final bool isSaved;
  final Color accentColor;
  final String categoryLabel;
  final bool isExpired;
  final VoidCallback? onToggleSave;

  const _ScholarshipDetailSheet({
    required this.scholarship,
    required this.isSaved,
    required this.accentColor,
    required this.categoryLabel,
    required this.isExpired,
    required this.onToggleSave,
  });

  Future<void> _apply() async {
    final uri = Uri.parse(scholarship.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  IconData get _icon => switch (scholarship.category) {
    'merit' => Icons.emoji_events_rounded,
    'need' => Icons.favorite_rounded,
    'exchange' => Icons.flight_rounded,
    _ => Icons.school_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy');
    final daysUntil = scholarship.daysUntil;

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
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // ── Header ──────────────────────────────────────────────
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
                          child: Icon(_icon, size: 24, color: accentColor),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                scholarship.name,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              Text(
                                scholarship.provider,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Badges ──────────────────────────────────────────────
                    Row(
                      children: [
                        CategoryBadge(label: categoryLabel, color: accentColor),
                        const SizedBox(width: 8),
                        CategoryBadge(
                          label: scholarship.region,
                          color: AppColors.textSecondary,
                        ),
                        if (isExpired) ...[
                          const SizedBox(width: 8),
                          CategoryBadge(
                            label: 'CLOSED',
                            color: AppColors.textMuted,
                          ),
                        ],
                        const Spacer(),
                        if (isSaved)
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
                                  'Saved',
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
                    const SizedBox(height: 20),

                    // ── Amount ──────────────────────────────────────────────
                    _SheetSection(
                      title: 'Award',
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: accentColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: accentColor.withAlpha(60)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.attach_money_rounded,
                              size: 20,
                              color: accentColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                scholarship.amount,
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── About ────────────────────────────────────────────────
                    _SheetSection(
                      title: 'About',
                      child: Text(
                        scholarship.description,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.6),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Eligibility ──────────────────────────────────────────
                    _SheetSection(
                      title: 'Eligibility',
                      child: _InfoRow(
                        icon: Icons.checklist_rounded,
                        color: accentColor,
                        text: scholarship.eligibility,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Age Range ────────────────────────────────────────────
                    _SheetSection(
                      title: 'Who Can Apply',
                      child: _InfoRow(
                        icon: Icons.person_rounded,
                        color: AppColors.textSecondary,
                        text: scholarship.ageRange,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Deadline ─────────────────────────────────────────────
                    _SheetSection(
                      title: 'Deadline',
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              size: 18,
                              color: accentColor,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Application Deadline',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    fmt.format(scholarship.deadline),
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (!isExpired)
                                    Text(
                                      daysUntil > 0
                                          ? '$daysUntil days remaining'
                                          : 'Today',
                                      style: TextStyle(
                                        color: daysUntil < 30
                                            ? AppColors.amber
                                            : AppColors.emerald,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  else
                                    Text(
                                      'Next date to be confirmed',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Apply button ─────────────────────────────────────────
                    ClickableCursor(
                      child: GestureDetector(
                        onTap: _apply,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: accentColor.withAlpha(isExpired ? 15 : 30),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor.withAlpha(isExpired ? 40 : 80),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Apply Now',
                                style: TextStyle(
                                  color: isExpired
                                      ? AppColors.textMuted
                                      : accentColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.open_in_new_rounded,
                                size: 14,
                                color: isExpired
                                    ? AppColors.textMuted
                                    : accentColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Save toggle ──────────────────────────────────────────
                    if (!isExpired && onToggleSave != null)
                      ClickableCursor(
                        child: GestureDetector(
                          onTap: onToggleSave,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSaved
                                  ? AppColors.rose.withAlpha(25)
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSaved
                                    ? AppColors.rose.withAlpha(80)
                                    : AppColors.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              isSaved ? 'Remove from Vault' : 'Save to Vault',
                              style: TextStyle(
                                color: isSaved
                                    ? AppColors.rose
                                    : AppColors.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InfoRow({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}
