import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/universities_data.dart';
import 'glass_card.dart';

/// Searchable, region-grouped university list. Reused by onboarding's
/// target-university question and the Settings "Target University" picker.
class UniversityPicker extends StatefulWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback? onSkip;
  final String title;
  final String subtitle;

  const UniversityPicker({
    super.key,
    required this.onSelect,
    this.selected,
    this.onSkip,
    this.title = '',
    this.subtitle = '',
  });

  @override
  State<UniversityPicker> createState() => _UniversityPickerState();
}

class _UniversityPickerState extends State<UniversityPicker> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<UniversityEntry>> get _grouped {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? kUniversities
        : kUniversities
              .where(
                (u) =>
                    u.name.toLowerCase().contains(q) ||
                    u.country.toLowerCase().contains(q) ||
                    u.region.toLowerCase().contains(q),
              )
              .toList();
    final map = <String, List<UniversityEntry>>{};
    for (final region in kUniversityRegions) {
      final list = filtered.where((u) => u.region == region).toList();
      if (list.isNotEmpty) map[region] = list;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title.isNotEmpty) ...[
          Text(widget.title, style: Theme.of(context).textTheme.displayMedium),
          if (widget.subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.subtitle,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 20),
        ],
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search universities or countries',
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: grouped.isEmpty
              ? Center(
                  child: Text(
                    'No universities match your search.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    for (final region in grouped.keys) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                        child: Text(
                          region.toUpperCase(),
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      for (final u in grouped[region]!)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _UniversityRow(
                            entry: u,
                            selected: u.name == widget.selected,
                            onTap: () => widget.onSelect(u.name),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
        if (widget.onSkip != null) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: widget.onSkip,
              child: Text(
                'Skip for now',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _UniversityRow extends StatelessWidget {
  final UniversityEntry entry;
  final bool selected;
  final VoidCallback onTap;
  const _UniversityRow({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  Color get _tierColor => switch (entry.tier) {
    'elite' => AppColors.amber,
    'strong' => AppColors.teal,
    _ => AppColors.emerald,
  };

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withAlpha(22)
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withAlpha(160)
                  : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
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
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.country,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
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
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared disclaimer shown wherever university requirement data is displayed.
class UniversityDisclaimer extends StatelessWidget {
  const UniversityDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Requirements shown are indicative. Always verify on the official '
            'university admissions page before applying.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
