import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../data/competitions_data.dart';
import '../../widgets/glass_card.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  String? _activeFilter; // null = All
  bool _showPast = false;

  static final _filters = [
    ('Math', 'math', AppColors.primary),
    ('Physics', 'physics', AppColors.teal),
    ('Essay', 'essay', AppColors.violet),
    ('Science', 'science', AppColors.emerald),
  ];

  List<CompetitionEntry> get _filtered {
    final all = List<CompetitionEntry>.from(kCompetitions)
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    if (_activeFilter == null) return all;
    return all.where((c) => c.categoryKey == _activeFilter).toList();
  }

  int get _urgentCount =>
      kCompetitions.where((c) => c.isUrgent && !c.isPast).length;

  @override
  Widget build(BuildContext context) {
    final entries = _filtered;
    // Past-deadline entries are hidden by default so students never see an
    // expired competition presented as something they can still apply to.
    final activeEntries = entries.where((c) => !c.isPast).toList();
    final pastEntries = entries.where((c) => c.isPast).toList();
    final hasPast = pastEntries.isNotEmpty;
    final pastRows = _showPast ? pastEntries.length : 0;
    final totalItems = activeEntries.length + (hasPast ? 1 + pastRows : 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(urgentCount: _urgentCount),
          _FilterRow(
            active: _activeFilter,
            filters: _filters,
            onSelect: (k) =>
                setState(() => _activeFilter = _activeFilter == k ? null : k),
          ),
          Expanded(
            child: entries.isEmpty
                ? _EmptyFilter(filter: _activeFilter)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                    itemCount: totalItems,
                    itemBuilder: (context, index) {
                      if (index < activeEntries.length) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _CompetitionCard(entry: activeEntries[index]),
                        );
                      }

                      final pastIndex = index - activeEntries.length;

                      if (pastIndex == 0) {
                        return Padding(
                          padding: EdgeInsets.only(
                            top: activeEntries.isNotEmpty ? 8 : 0,
                            bottom: 4,
                          ),
                          child: _PastSectionHeader(
                            count: pastEntries.length,
                            isExpanded: _showPast,
                            onTap: () => setState(() => _showPast = !_showPast),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CompetitionCard(
                          entry: pastEntries[pastIndex - 1],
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

class _PastSectionHeader extends StatelessWidget {
  final int count;
  final bool isExpanded;
  final VoidCallback onTap;

  const _PastSectionHeader({
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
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

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int urgentCount;
  const _Header({required this.urgentCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Competition Tracker',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (urgentCount > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.amber.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 12,
                        color: AppColors.amber,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$urgentCount deadline${urgentCount > 1 ? 's' : ''} within 30 days',
                        style: TextStyle(
                          color: AppColors.amber,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                '${kCompetitions.length} competitions tracked',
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

class _FilterRow extends StatelessWidget {
  final String? active;
  final List<(String, String, Color)> filters;
  final ValueChanged<String> onSelect;

  const _FilterRow({
    required this.active,
    required this.filters,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _Chip(
            label: 'All',
            color: AppColors.textPrimary,
            isSelected: active == null,
            onTap: () => onSelect('all'),
          ),
          ...filters.map(
            (f) => _Chip(
              label: f.$1,
              color: f.$3,
              isSelected: active == f.$2,
              onTap: () => onSelect(f.$2),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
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

// ─── Competition card ─────────────────────────────────────────────────────────

class _CompetitionCard extends StatelessWidget {
  final CompetitionEntry entry;
  const _CompetitionCard({required this.entry});

  // ── Visual properties derived from entry state ───────────────────────────

  Color get _categoryColor => switch (entry.categoryKey) {
    'math' => AppColors.primary,
    'physics' => AppColors.teal,
    'essay' => AppColors.violet,
    'science' => AppColors.emerald,
    'computerScience' => AppColors.amber,
    _ => AppColors.textSecondary,
  };

  IconData get _categoryIcon => switch (entry.categoryKey) {
    'math' => Icons.functions_rounded,
    'physics' => Icons.science_rounded,
    'essay' => Icons.edit_document,
    'science' => Icons.biotech_rounded,
    'computerScience' => Icons.code_rounded,
    _ => Icons.star_rounded,
  };

  // Border colour communicates urgency at a glance.
  Color get _borderColor {
    if (entry.isPast) return AppColors.border;
    if (entry.isClosing) return AppColors.rose.withAlpha(120);
    if (entry.isUrgent) return AppColors.amber.withAlpha(100);
    return _categoryColor.withAlpha(50);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: icon + name + urgency badge ───────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: entry.isPast
                      ? AppColors.textMuted.withAlpha(20)
                      : _categoryColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _categoryIcon,
                  size: 20,
                  color: entry.isPast ? AppColors.textMuted : _categoryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: entry.isPast
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.organizer,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _UrgencyBadge(entry: entry),
            ],
          ),

          const SizedBox(height: 12),

          // ── Description ────────────────────────────────────────────────
          Text(
            entry.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: entry.isPast
                  ? AppColors.textMuted
                  : AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 14),

          // ── Deadline row + button ─────────────────────────────────────
          Row(
            children: [
              // Category badge
              CategoryBadge(
                label: entry.category,
                color: entry.isPast ? AppColors.textMuted : _categoryColor,
              ),
              if (entry.inviteOnly) ...[
                const SizedBox(width: 6),
                CategoryBadge(
                  label: 'Invite Only',
                  color: AppColors.amber,
                  icon: Icons.lock_outline_rounded,
                ),
              ],
              const Spacer(),
              // Deadline
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event_rounded,
                        size: 12,
                        color: entry.isPast
                            ? AppColors.textMuted
                            : entry.isClosing
                            ? AppColors.rose
                            : entry.isUrgent
                            ? AppColors.amber
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        fmt.format(entry.deadline),
                        style: TextStyle(
                          color: entry.isPast
                              ? AppColors.textMuted
                              : entry.isClosing
                              ? AppColors.rose
                              : entry.isUrgent
                              ? AppColors.amber
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (!entry.isPast)
                    Text(
                      '${entry.daysUntil} day${entry.daysUntil == 1 ? '' : 's'} away',
                      style: TextStyle(
                        color: entry.isClosing
                            ? AppColors.rose
                            : entry.isUrgent
                            ? AppColors.amber
                            : AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else
                    Text(
                      'Next date to be confirmed',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── CTA button ─────────────────────────────────────────────────
          _CTAButton(entry: entry, categoryColor: _categoryColor),
        ],
      ),
    );
  }
}

// ─── Urgency badge ────────────────────────────────────────────────────────────

class _UrgencyBadge extends StatelessWidget {
  final CompetitionEntry entry;
  const _UrgencyBadge({required this.entry});

  @override
  Widget build(BuildContext context) {
    if (entry.isPast) {
      return _badge('CLOSED', AppColors.textMuted);
    }
    if (entry.isClosing) {
      return _badge('CLOSING', AppColors.rose);
    }
    if (entry.isUrgent) {
      return _badge('SOON', AppColors.amber);
    }
    return const SizedBox.shrink();
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withAlpha(70)),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    ),
  );
}

// ─── CTA button ───────────────────────────────────────────────────────────────

class _CTAButton extends StatelessWidget {
  final CompetitionEntry entry;
  final Color categoryColor;

  const _CTAButton({required this.entry, required this.categoryColor});

  Future<void> _launch() async {
    final uri = Uri.parse(entry.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color fg = entry.isPast ? AppColors.textMuted : categoryColor;
    final Color bg = entry.isPast
        ? AppColors.textMuted.withAlpha(12)
        : categoryColor.withAlpha(25);
    final Color border = entry.isPast
        ? AppColors.border
        : categoryColor.withAlpha(70);

    return ClickableCursor(
      child: GestureDetector(
        onTap: _launch,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                entry.isPast
                    ? Icons.open_in_new_rounded
                    : Icons.open_in_new_rounded,
                size: 14,
                color: fg,
              ),
              const SizedBox(width: 8),
              Text(
                entry.isPast
                    ? 'View Archive'
                    : entry.inviteOnly
                    ? 'Learn More'
                    : 'Register / Learn More',
                style: TextStyle(
                  color: fg,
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

// ─── Empty filter state ───────────────────────────────────────────────────────

class _EmptyFilter extends StatelessWidget {
  final String? filter;
  const _EmptyFilter({this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              'No ${filter ?? ''} competitions found.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
