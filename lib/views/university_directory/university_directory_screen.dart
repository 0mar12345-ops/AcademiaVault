import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../data/universities_data.dart';
import '../../data/university_locations.dart';
import '../../widgets/university_picker.dart';
import '../../widgets/glass_card.dart';
import 'university_globe.dart';

const _kRegionFilters = <String>[
  'All',
  'UK',
  'USA',
  'Canada',
  'UAE',
  'Middle East',
  'Asia',
  'Europe',
  'Africa',
  'South America',
  'Singapore',
  'Australia',
];

Future<void> _launchUniversityUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class UniversityDirectoryScreen extends StatefulWidget {
  const UniversityDirectoryScreen({super.key});

  @override
  State<UniversityDirectoryScreen> createState() =>
      _UniversityDirectoryScreenState();
}

enum _ViewMode { list, globe }

class _UniversityDirectoryScreenState extends State<UniversityDirectoryScreen> {
  String _selectedRegion = 'All';
  _ViewMode _viewMode = _ViewMode.list;
  final Map<String, GlobalKey<_UniversityDirectoryCardState>> _cardKeys = {};

  GlobalKey<_UniversityDirectoryCardState> _keyFor(String name) {
    return _cardKeys.putIfAbsent(
      name,
      () => GlobalKey<_UniversityDirectoryCardState>(),
    );
  }

  void _openUniversity(String name) {
    setState(() => _viewMode = _ViewMode.list);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _cardKeys[name];
      final ctx = key?.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        alignment: 0.1,
      );
      key!.currentState?.expand();
    });
  }

  void _handleGlobeSelect(List<String> names) {
    if (names.isEmpty) return;
    if (names.length == 1) {
      _openUniversity(names.first);
      return;
    }
    _showMultiSelectionPicker(names);
  }

  void _showMultiSelectionPicker(List<String> names) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    final content = _MultiUniversityList(
      names: names,
      onPick: (name) {
        Navigator.of(context).pop();
        _openUniversity(name);
      },
    );
    if (isWide) {
      showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: AppColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420, maxHeight: 480),
            child: content,
          ),
        ),
      );
    } else {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surfaceElevated,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => content,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedRegion == 'All'
        ? kUniversities
        : kUniversities.where((u) => u.region == _selectedRegion).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(
          'University Directory',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1060),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'University Directory',
                  style: AppFonts.serif(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Admissions requirements, deadlines, and application '
                  'links. Always confirm dates on the university\'s own '
                  'admissions page.',
                  style: AppFonts.sans(fontSize: 14, height: 1.6),
                ),
                const SizedBox(height: 20),
                _ViewModeToggle(
                  mode: _viewMode,
                  onChanged: (m) => setState(() => _viewMode = m),
                ),
                const SizedBox(height: 20),
                _RegionFilterRow(
                  selected: _selectedRegion,
                  onSelected: (r) => setState(() => _selectedRegion = r),
                ),
                const SizedBox(height: 28),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No universities in this region yet. Check back soon.',
                      style: AppFonts.sans(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                else if (_viewMode == _ViewMode.globe) ...[
                  UniversityGlobe(
                    universityNames: filtered.map((u) => u.name).toList(),
                    onSelect: _handleGlobeSelect,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      "Pins show each university's main campus city. "
                      'Drag to rotate, tap a pin to open it.',
                      textAlign: TextAlign.center,
                      style: AppFonts.sans(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ] else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 720;
                      if (!isWide) {
                        return Column(
                          children: filtered
                              .map(
                                (u) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _UniversityDirectoryCard(
                                    key: _keyFor(u.name),
                                    entry: u,
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: filtered
                            .map(
                              (u) => SizedBox(
                                width: (constraints.maxWidth - 20) / 2,
                                child: _UniversityDirectoryCard(
                                  key: _keyFor(u.name),
                                  entry: u,
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                const SizedBox(height: 32),
                _CreateProfileCta(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── View mode toggle ─────────────────────────────────────────────────────────

class _ViewModeToggle extends StatelessWidget {
  final _ViewMode mode;
  final ValueChanged<_ViewMode> onChanged;

  const _ViewModeToggle({required this.mode, required this.onChanged});

  Widget _segment(String label, _ViewMode value) {
    final isSelected = mode == value;
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGlow
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppFonts.sans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColors.primaryLight
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _segment('List', _ViewMode.list),
        const SizedBox(width: 8),
        _segment('Globe', _ViewMode.globe),
      ],
    );
  }
}

// ─── Multi selection list (shown when several pins are tapped at once) ────────

class _MultiUniversityList extends StatelessWidget {
  final List<String> names;
  final ValueChanged<String> onPick;

  const _MultiUniversityList({required this.names, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Multiple universities here',
            style: AppFonts.serif(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Pick one to open it.',
            style: AppFonts.sans(fontSize: 12.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: names.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final name = names[index];
                final location = universityLocations[name];
                UniversityEntry? entry;
                for (final u in kUniversities) {
                  if (u.name == name) {
                    entry = u;
                    break;
                  }
                }
                final parts = <String>[
                  if (location != null) location.city,
                  if (entry != null) entry.country,
                ];
                final subtitle = parts.join(', ');

                return ClickableCursor(
                  child: GestureDetector(
                    onTap: () => onPick(name),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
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

// ─── Region filter row ────────────────────────────────────────────────────────

class _RegionFilterRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _RegionFilterRow({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _kRegionFilters.map((r) {
        final isSelected = r == selected;
        return ClickableCursor(
          child: GestureDetector(
            onTap: () => onSelected(r),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGlow
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                r,
                style: AppFonts.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primaryLight
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Visit admissions button ─────────────────────────────────────────────────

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

// ─── University card ─────────────────────────────────────────────────────────

class _UniversityDirectoryCard extends StatefulWidget {
  final UniversityEntry entry;
  const _UniversityDirectoryCard({super.key, required this.entry});

  @override
  State<_UniversityDirectoryCard> createState() =>
      _UniversityDirectoryCardState();
}

class _UniversityDirectoryCardState extends State<_UniversityDirectoryCard> {
  bool _expanded = false;

  /// Expands the card when opened from outside, for example from a tap on
  /// the globe view. Does nothing if already expanded.
  void expand() {
    if (!_expanded) setState(() => _expanded = true);
  }

  Color get _tierColor => switch (widget.entry.tier) {
    'elite' => AppColors.amber,
    'strong' => AppColors.teal,
    _ => AppColors.emerald,
  };

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final reqSummary = e.ibReq.isNotEmpty
        ? 'IB: ${e.ibReq}'
        : 'A-Level: ${e.aLevelReq}';

    return ClickableCursor(
      child: GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _expanded ? _tierColor.withAlpha(120) : AppColors.border,
              width: _expanded ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: AppFonts.serif(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          e.country,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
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
                  const SizedBox(width: 4),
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
                reqSummary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      e.applicationDeadline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Most recently known cycle. Confirm on the official page.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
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
                              color: AppColors.surface,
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
                Padding(
                  padding: const EdgeInsets.only(left: 140, bottom: 6),
                  child: Text(
                    'Most recently known cycle. Confirm on the official page.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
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

// ─── Create-profile CTA ───────────────────────────────────────────────────────

class _CreateProfileCta extends StatelessWidget {
  const _CreateProfileCta();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.primaryGlow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Want personalized guidance for your target university?',
            textAlign: TextAlign.center,
            style: AppFonts.serif(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => context.go('/auth'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
            ),
            child: Text(
              'Create a Free Profile',
              style: AppFonts.sans(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
