import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/glass_card.dart';

/// Plain-language privacy explainer — not a compliance badge. No logos,
/// seals, or marketing flourishes; just what AcademiaVault does and doesn't
/// do with student data, in the same voice as the Terms/Privacy pages.
class TrustScreen extends StatelessWidget {
  const TrustScreen({super.key});

  static const _sections = [
    _Section(
      title: 'Our Commitment',
      body:
          'AcademiaVault is designed with data privacy as a core principle, '
          'not an afterthought. Our platform is built to align with GDPR, '
          'FERPA, and international student data protection standards.',
    ),
    _Section(
      title: "What We Don't Do",
      body:
          '• We do not sell student data to third parties\n'
          '• We do not use behavioral advertising trackers\n'
          '• We do not share data with advertisers\n'
          '• We do not use student data to train AI models',
    ),
    _Section(
      title: 'What We Do',
      body:
          '• Cookie consent is granular and opt-in for Performance and '
          'Marketing categories (see our Cookie Preferences)\n'
          '• Users can request full account and data deletion at any time '
          'by contacting hello@academiavault.com\n'
          '• Data is stored securely via Google Firebase infrastructure '
          'with industry-standard encryption\n'
          '• We are ready to sign a standard Data Privacy Agreement (DPA) '
          'or the National Student Data Privacy Agreement (NDPA) for any '
          'school partnership',
    ),
    _Section(
      title: 'For Schools',
      body:
          "If your school is considering AcademiaVault, we're happy to "
          'discuss a formal Data Privacy Agreement before any student data '
          'is involved. Contact hello@academiavault.com to start that '
          'conversation.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
          'Privacy & Trust Center',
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
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy & Trust Center',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'How AcademiaVault handles your data, plainly explained.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),
                ..._sections.map((s) => _SectionTile(section: s)),
                Container(height: 1, color: AppColors.border),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  children: [
                    _InlineLink(
                      label: 'Privacy Policy',
                      onTap: () => context.push('/privacy'),
                    ),
                    _InlineLink(
                      label: 'Terms of Service',
                      onTap: () => context.push('/terms'),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});
}

class _SectionTile extends StatelessWidget {
  final _Section section;
  const _SectionTile({required this.section});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            section.body,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _InlineLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
