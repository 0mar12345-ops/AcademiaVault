import 'package:flutter/material.dart';
import '../../core/theme.dart';

// ─── Data ──────────────────────────────────────────────────────────────────────

class _GradeBand {
  final String band;
  final Color color;
  final String qce;
  final String alevel;
  final String ib;
  final String ap;
  final String readiness;

  const _GradeBand({
    required this.band,
    required this.color,
    required this.qce,
    required this.alevel,
    required this.ib,
    required this.ap,
    required this.readiness,
  });
}

class _UniReq {
  final String name;
  final String subtitle;
  final String focus;
  final String requirement;
  final String equiv;
  final Color color;

  const _UniReq({
    required this.name,
    required this.subtitle,
    required this.focus,
    required this.requirement,
    required this.equiv,
    required this.color,
  });
}

final _kGradeBands = [
  _GradeBand(
    band: 'Outstanding',
    color: AppColors.emerald,
    qce: '25/25  VHA',
    alevel: 'A*',
    ib: '7',
    ap: '5',
    readiness: 'Competitive for top-ranked universities globally (Top 20)',
  ),
  _GradeBand(
    band: 'Excellent',
    color: AppColors.teal,
    qce: '22–24  HA',
    alevel: 'A',
    ib: '6',
    ap: '4–5',
    readiness: 'Competitive for strong global universities (Top 100)',
  ),
  _GradeBand(
    band: 'Strong',
    color: AppColors.violet,
    qce: '18–21  SA',
    alevel: 'B',
    ib: '5',
    ap: '3–4',
    readiness: 'Competitive for strong regional and national universities',
  ),
  _GradeBand(
    band: 'Satisfactory',
    color: AppColors.amber,
    qce: '14–17  SA',
    alevel: 'C',
    ib: '4',
    ap: '3',
    readiness: 'Meets entry requirements at most universities',
  ),
  _GradeBand(
    band: 'Developing',
    color: AppColors.rose,
    qce: 'Below 14',
    alevel: 'D / E',
    ib: '1–3',
    ap: '1–2',
    readiness: 'May need a foundation year or alternative entry pathway',
  ),
];

final _kUniReqs = [
  _UniReq(
    name: 'MBZUAI',
    subtitle: 'Mohamed bin Zayed University of AI',
    focus: 'Graduate school only - AI, ML, Computer Vision, NLP',
    requirement:
        'Strong undergraduate honours degree in CS or related STEM field. Research experience and publications valued highly.',
    equiv: 'IB 38+ · A-Level A*AA · QCE 24+',
    color: AppColors.primary,
  ),
  _UniReq(
    name: 'Khalifa University',
    subtitle: 'Abu Dhabi - STEM programs',
    focus: 'Engineering, Computing, Sciences, Architecture',
    requirement:
        'High school average 90%+ or SAT 1300+. Strong performance in Math and Sciences. Assessed automatically at admission.',
    equiv: 'IB 35+ · A-Level AAB · QCE 22+',
    color: AppColors.teal,
  ),
  _UniReq(
    name: 'NYU Abu Dhabi',
    subtitle: 'New York University Abu Dhabi',
    focus: 'All undergraduate programs, need-blind admissions',
    requirement:
        'Top 5–10% of applicant pool worldwide. Holistic review: no single cutoff. Leadership, research, and unique contributions matter as much as grades.',
    equiv: 'IB 38+ · A-Level A*AA · QCE 24+',
    color: AppColors.violet,
  ),
  _UniReq(
    name: 'AUS',
    subtitle: 'American University of Sharjah',
    focus: 'All undergraduate programs across all colleges',
    requirement:
        'High school average 85%+ for most programs. Engineering and Architecture typically require 90%+. SAT/ACT accepted in lieu.',
    equiv: 'IB 32+ · A-Level ABB · QCE 20+',
    color: AppColors.amber,
  ),
];

// ─── Screen ────────────────────────────────────────────────────────────────────

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSubtitle(context),
                const SizedBox(height: 28),
                _buildSectionLabel(context, 'Grade Equivalence'),
                const SizedBox(height: 4),
                _buildColumnKeyBar(),
                const SizedBox(height: 10),
                ..._kGradeBands.map(
                  (b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _GradeBandCard(band: b),
                  ),
                ),
                const SizedBox(height: 28),
                _buildSectionLabel(context, 'UAE University Benchmarks'),
                const SizedBox(height: 4),
                _buildSectionNote(
                  context,
                  'Indicative competitive-admission benchmarks. Always verify on the official university admissions page.',
                ),
                const SizedBox(height: 12),
                ..._kUniReqs.map(
                  (u) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UniReqCard(uni: u),
                  ),
                ),
                const SizedBox(height: 24),
                _buildDisclaimer(context),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      floating: true,
      snap: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Curriculum Guide',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.teal.withAlpha(25),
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
            child: Text(
              'A quick-reference guide to how grades in QCE, A-Levels, IB, and AP compare, and what they signal to admissions teams.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildSectionNote(BuildContext context, String note) {
    return Text(
      note,
      style: TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.4),
    );
  }

  // Column key bar shown once above all grade band cards
  Widget _buildColumnKeyBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Left spacer to align with the left colour bar in band cards
          const SizedBox(width: 6),
          // Grade band label column
          SizedBox(
            width: 88,
            child: Text(
              'Band',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
          for (final label in const ['QCE', 'A-Level', 'IB', 'AP'])
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: AppColors.textMuted,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Grade bands are indicative equivalences used for general guidance only. University admissions consider many factors beyond grades. Always consult official university requirements before applying.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Grade band card ──────────────────────────────────────────────────────────

class _GradeBandCard extends StatelessWidget {
  final _GradeBand band;
  const _GradeBandCard({required this.band});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: band.color.withAlpha(60)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left colour accent bar
              Container(width: 4, color: band.color),
              // Card content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Band label
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: band.color.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: band.color.withAlpha(80),
                              ),
                            ),
                            child: Text(
                              band.band.toUpperCase(),
                              style: TextStyle(
                                color: band.color,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Grade cells row
                      Row(
                        children: [
                          _GradeCell(
                            label: 'QCE',
                            value: band.qce,
                            color: band.color,
                          ),
                          _GradeCell(
                            label: 'A-Level',
                            value: band.alevel,
                            color: band.color,
                          ),
                          _GradeCell(
                            label: 'IB',
                            value: band.ib,
                            color: band.color,
                          ),
                          _GradeCell(
                            label: 'AP',
                            value: band.ap,
                            color: band.color,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Readiness descriptor
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: band.color.withAlpha(15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.school_rounded,
                              size: 12,
                              color: band.color,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                band.readiness,
                                style: TextStyle(
                                  color: band.color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradeCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _GradeCell({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── UAE university card ──────────────────────────────────────────────────────

class _UniReqCard extends StatelessWidget {
  final _UniReq uni;
  const _UniReqCard({required this.uni});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: uni.color.withAlpha(55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: uni.color.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: uni.color.withAlpha(60)),
                ),
                child: Icon(
                  Icons.account_balance_rounded,
                  size: 18,
                  color: uni.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uni.name,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      uni.subtitle,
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
            ],
          ),
          const SizedBox(height: 10),
          // Focus line
          Text(
            uni.focus,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          // Requirement box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.checklist_rounded, size: 14, color: uni.color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    uni.requirement,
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
          const SizedBox(height: 10),
          // Equivalence chips row
          Row(
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                uni.equiv,
                style: TextStyle(
                  color: uni.color,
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
