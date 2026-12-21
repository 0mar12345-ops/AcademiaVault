import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

// ─── Terms of Service ─────────────────────────────────────────────────────────

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalPage(
      title: 'Terms of Service',
      lastUpdated: 'June 2026',
      sections: [
        _Section(
          title: '1. Acceptance of Terms',
          body:
              'By creating an account or using AcademiaVault in any way, you '
              'agree to be bound by these Terms of Service and our Privacy '
              'Policy. If you do not agree to these terms, please do not use '
              'the platform.',
        ),
        _Section(
          title: '2. Description of Service',
          body:
              'AcademiaVault is an educational platform that helps students '
              'discover and track international competitions, manage academic '
              'achievements and leadership roles, and receive coaching on '
              'essays and problem-solving. The platform also includes profile '
              'analysis, competitive ranking, and university application '
              'preparation tools.\n\n'
              'AcademiaVault is provided for personal, non-commercial, '
              'educational use only.',
        ),
        _Section(
          title: '3. User Accounts and Responsibilities',
          body:
              'When you create an account, you agree to:\n\n'
              '• Provide accurate and truthful information about yourself\n'
              '• Keep your login credentials secure and confidential\n'
              '• Be responsible for all activity that occurs under your account\n'
              '• Not share your account with others\n'
              '• Notify us immediately at hello@academiavault.com if you '
              'suspect unauthorised access to your account\n\n'
              'You must be at least 13 years old to use AcademiaVault. If '
              'you are under 18, you should have consent from a parent or '
              'guardian before creating an account.',
        ),
        _Section(
          title: '4. Acceptable Use Policy',
          body:
              'You agree not to use AcademiaVault to:\n\n'
              '• Submit false or misleading information about your academic '
              'achievements or qualifications\n'
              '• Post or transmit any content that is illegal, harmful, '
              'abusive, harassing, or fraudulent\n'
              '• Attempt to gain unauthorised access to any part of the '
              'platform, its servers, or other users\' accounts\n'
              '• Reverse-engineer, decompile, or otherwise attempt to extract '
              'the source code of the platform\n'
              '• Use automated tools or bots to scrape, crawl, or extract '
              'data from AcademiaVault\n'
              '• Reproduce, distribute, or resell any part of the platform '
              'or its content without written permission\n'
              '• Use the platform in any way that violates applicable laws '
              'or regulations\n\n'
              'We reserve the right to remove content or suspend accounts '
              'that violate this policy.',
        ),
        _Section(
          title: '5. Academic Coach - Educational Guidance Only',
          body:
              'AcademiaVault includes a coaching tool that generates '
              'automated responses to your queries based on the content you '
              'provide. This is designed for educational guidance only.\n\n'
              'Coaching outputs do not constitute professional academic, '
              'legal, medical, psychological, financial, or career advice. '
              'AcademiaVault makes no guarantees about the accuracy, '
              'completeness, or suitability of any coaching output for any '
              'specific purpose. You should always verify important '
              'information independently and consult qualified professionals '
              'for decisions that matter.\n\n'
              'In particular, no coaching output should be treated as '
              'authoritative guidance on specific university admission '
              'requirements, scholarship eligibility, or competition rules. '
              'Always refer to official sources.',
        ),
        _Section(
          title: '6. Subscription and Payment Terms',
          body:
              'AcademiaVault is currently free to use during its beta '
              'period. No payment information is collected.\n\n'
              'Paid subscription tiers are planned for the future. If and '
              'when paid features are introduced:\n\n'
              '• We will provide clear, transparent pricing before any '
              'charges are applied\n'
              '• We will give reasonable advance notice of any changes to '
              'paid plans\n'
              '• You will always have the option to cancel before being '
              'charged\n'
              '• Refund terms will be stated clearly at the time of purchase\n\n'
              'Until paid plans are formally launched, nothing in these '
              'Terms creates any obligation to pay.',
        ),
        _Section(
          title: '7. Intellectual Property',
          body:
              'All content on AcademiaVault, including the design, code, '
              'text, branding, and data structures, is owned by '
              'AcademiaVault or its licensors and is protected by applicable '
              'intellectual property laws.\n\n'
              'Your own academic data, the subjects, achievements, '
              'competitions, and profile information you enter, belongs to '
              'you. By using AcademiaVault, you grant us a limited, '
              'non-exclusive, royalty-free licence to store and process your '
              'data solely for the purpose of providing the service to you.\n\n'
              'You may not reproduce, distribute, publicly display, or '
              'commercialise any part of the AcademiaVault platform or its '
              'content without our prior written permission.',
        ),
        _Section(
          title: '8. Termination',
          body:
              'You may delete your account at any time by contacting us at '
              'hello@academiavault.com. We will process your request within '
              '30 days and delete your personal data in accordance with our '
              'Privacy Policy.\n\n'
              'AcademiaVault reserves the right to suspend or permanently '
              'terminate your access to the platform if you violate these '
              'Terms of Service. In serious cases, such as fraud, abuse, '
              'or illegal activity, we may act without prior notice.\n\n'
              'On termination, your right to use the platform ceases '
              'immediately. Provisions of these Terms that by their nature '
              'should survive termination will do so, including Sections 5, '
              '7, 9, and 10.',
        ),
        _Section(
          title: '9. Limitation of Liability',
          body:
              'AcademiaVault is provided "as is" and "as available," without '
              'warranty of any kind, express or implied.\n\n'
              'To the fullest extent permitted by applicable law, '
              'AcademiaVault and its operators, employees, and affiliates '
              'shall not be liable for any indirect, incidental, special, '
              'consequential, or punitive damages arising from your use of '
              'the platform, including, without limitation:\n\n'
              '• Competition outcomes or prize results\n'
              '• University or scholarship application decisions\n'
              '• Decisions made in reliance on coaching outputs or analysis\n'
              '• Loss of data or service interruptions\n\n'
              'Our total liability in connection with any claim arising from '
              'your use of AcademiaVault shall not exceed the amount you '
              'have paid us in the twelve months preceding the claim (which, '
              'during the free beta period, is zero).',
        ),
        _Section(
          title: '10. Governing Law',
          body:
              'These Terms of Service are governed by and construed in '
              'accordance with the laws of the United Arab Emirates. Any '
              'disputes arising out of or relating to these Terms or your '
              'use of AcademiaVault shall be subject to the exclusive '
              'jurisdiction of the courts of the United Arab Emirates.',
        ),
        _Section(
          title: '11. Changes to These Terms',
          body:
              'We may update these Terms of Service from time to time to '
              'reflect changes to our service or applicable law. If we make '
              'material changes, we will notify you through the platform '
              'before the changes take effect. Continued use of AcademiaVault '
              'after updated Terms take effect constitutes your acceptance '
              'of the new terms.',
        ),
        _Section(
          title: '12. Contact',
          body:
              'If you have any questions about these Terms of Service, '
              'please contact us at hello@academiavault.com. We will do our '
              'best to respond within five business days.',
        ),
      ],
    );
  }
}

// ─── Privacy Policy ───────────────────────────────────────────────────────────

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalPage(
      title: 'Privacy Policy',
      lastUpdated: '21 December 2026',
      sections: [
        _Section(
          title: '1. Who We Are',
          body:
              'AcademiaVault is an educational platform for students. This '
              'Privacy Policy explains how we collect, use, store, and '
              'protect personal data when you use our platform.\n\n'
              'This policy applies to all users of AcademiaVault and is '
              'designed to be consistent with the General Data Protection '
              'Regulation (GDPR) and other applicable privacy laws.',
        ),
        _Section(
          title: '2. What Data We Collect',
          body:
              'We collect the following categories of personal data:\n\n'
              '• Account data - your name and email address, collected when '
              'you create an account via Google Sign-In or email\n'
              '• Profile data - year level, school name, academic interests, '
              'subjects, grades, and any other information you voluntarily '
              'enter into your profile\n'
              '• Activity data - competitions, achievements, leadership '
              'roles, and academic records you add to your Vault\n'
              '• Coaching session content - messages and queries you send to '
              'the Academic Coach, and the responses generated\n'
              '• Photos of problems - if you choose to photograph a problem '
              'for the Academic Coach, the photo is resized on your device '
              'and sent to Google Gemini so it can read the problem. We do '
              'not save the photo. We save only the text the Coach reads '
              'from it, which appears in your coaching history\n'
              '• Usage data - basic information about how you use the '
              'platform, such as which features you access and when\n\n'
              'We do not collect financial information. We do not collect '
              'precise location data. School name is optional and only '
              'stored if you provide it.',
        ),
        _Section(
          title: '3. Legal Basis for Processing',
          body:
              'We process your personal data on the following legal bases:\n\n'
              '• Contract - processing is necessary to provide the '
              'AcademiaVault service you have signed up for\n'
              '• Legitimate interests - processing anonymised usage data to '
              'improve the platform, where this does not override your '
              'privacy rights\n'
              '• Consent - where you have explicitly agreed to optional '
              'features (such as appearing on the leaderboard)',
        ),
        _Section(
          title: '4. How Data Is Stored',
          body:
              'Your data is stored using Google Firebase services:\n\n'
              '• Firebase Authentication manages your login credentials\n'
              '• Cloud Firestore stores your profile, Vault data, and '
              'coaching history\n\n'
              'Google Firebase is hosted on Google Cloud infrastructure. Our '
              'Firebase project is configured to operate in compliance with '
              'Google\'s data processing terms. For more information, see '
              'Google\'s Privacy Policy at policies.google.com/privacy.\n\n'
              'We take reasonable technical and organisational measures to '
              'protect your data from unauthorised access, disclosure, '
              'alteration, or destruction.',
        ),
        _Section(
          title: '5. How Data Is Used',
          body:
              'We use your personal data to:\n\n'
              '• Create and manage your account\n'
              '• Provide and personalise AcademiaVault\'s features, '
              'including your Achievement Score, profile analysis, and '
              'competition recommendations\n'
              '• Power the Academic Coach responses based on your profile '
              'and queries\n'
              '• Send important service notifications (not marketing emails)\n'
              '• Improve the platform through anonymised usage analysis\n\n'
              'The Global Student Index leaderboard uses anonymised, '
              'aggregated scores derived from your profile data. Your name '
              'and personal details are never shared with or displayed to '
              'other users without your knowledge.',
        ),
        _Section(
          title: '6. We Never Sell Your Data',
          body:
              'We do not sell, rent, lease, or share your personal data '
              'with any third parties for commercial or advertising purposes. '
              'This is unconditional, not qualified by any fine print.',
        ),
        _Section(
          title: '7. Your Rights',
          body:
              'You have the following rights regarding your personal data:\n\n'
              '• Right to access - you can request a copy of the personal '
              'data we hold about you\n'
              '• Right to correction - you can update most of your data '
              'directly in the app; for anything else, contact us\n'
              '• Right to deletion - you can request full deletion of your '
              'account and all associated data at any time\n'
              '• Right to portability - you can request your data in a '
              'portable format\n'
              '• Right to object - you can object to processing based on '
              'legitimate interests\n'
              '• Right to restrict processing - you can request that we '
              'limit how we use your data in certain circumstances\n\n'
              'To exercise any of these rights, email us at '
              'hello@academiavault.com with the subject "Privacy Request." '
              'We will respond within 30 days. If you are in the EEA, you '
              'also have the right to lodge a complaint with your local data '
              'protection authority.',
        ),
        _Section(
          title: '8. Cookies and Local Storage',
          body:
              'Firebase Authentication uses browser cookies and local '
              'storage to maintain your login session. These are strictly '
              'necessary for the platform to function and cannot be '
              'disabled without logging you out.\n\n'
              'Beyond what\'s required to run, AcademiaVault gives you '
              'granular control over cookies through three categories:\n\n'
              '• Necessary - required for login, security, and core '
              'functionality. Always on and cannot be disabled\n'
              '• Performance - helps us understand how AcademiaVault is '
              'used so we can improve it\n'
              '• Marketing - used to measure the effectiveness of outreach '
              'campaigns\n\n'
              'Performance and Marketing cookies are opt-in and default to '
              'off. Nothing in either category is enabled unless you '
              'choose to turn it on, and no personal data is shared with '
              'third parties. You can review or change your choices at any '
              'time via the "Cookie Preferences" link in the footer or in '
              'Settings. You can also clear cookies through your browser '
              'settings at any time, but this will end your session.',
        ),
        _Section(
          title: '9. Third-Party Services',
          body:
              'AcademiaVault uses the following third-party services that '
              'may process your data:\n\n'
              '• Google Firebase (authentication, database) - governed by '
              'Google\'s Terms of Service and Privacy Policy\n'
              '• Google Gemini (coaching and analysis features) - your '
              'inputs, including any photo you choose to send, are '
              'processed by Google\'s AI systems in accordance with '
              'Google\'s terms for AI products\n\n'
              'We do not use third-party advertising networks, social media '
              'trackers, or general-purpose analytics platforms.',
        ),
        _Section(
          title: '10. Data Retention',
          body:
              'We keep your personal data for as long as your account is '
              'active. If you request deletion, we will remove your personal '
              'data within 30 days. Anonymised aggregate data, data that '
              'cannot be traced back to you, may be retained indefinitely '
              'to support platform improvements. Photos you send to the '
              'Coach are not kept by us, so deleting your coaching history '
              'or account removes everything we hold from them.',
        ),
        _Section(
          title: '11. Children\'s Privacy',
          body:
              'AcademiaVault is not intended for use by children under the '
              'age of 13. We do not knowingly collect personal data from '
              'children under 13. If we become aware that we have '
              'inadvertently collected data from a child under 13 without '
              'appropriate consent, we will delete it promptly.\n\n'
              'If you believe your child has created an account without '
              'consent, please contact us at hello@academiavault.com.',
        ),
        _Section(
          title: '12. Changes to This Policy',
          body:
              'If we make material changes to this Privacy Policy, we will '
              'notify you through the platform before the changes take '
              'effect. Continued use of AcademiaVault after changes take '
              'effect means you accept the updated policy. We will always '
              'keep a "Last updated" date at the top of this page.',
        ),
        _Section(
          title: '13. Contact Us',
          body:
              'For any privacy-related questions, requests, or concerns, '
              'please contact us at hello@academiavault.com. We will do '
              'our best to respond within five business days.',
        ),
      ],
    );
  }
}

// ─── Shared layout ────────────────────────────────────────────────────────────

class _Section {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});
}

class _LegalPage extends StatelessWidget {
  final String title;
  final String lastUpdated;
  final List<_Section> sections;

  const _LegalPage({
    required this.title,
    required this.lastUpdated,
    required this.sections,
  });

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
          title,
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
                  'Last updated: $lastUpdated',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 28),
                ...sections.map((s) => _SectionTile(section: s)),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
