import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class _FaqItem {
  final String question;
  final String answer;
  const _FaqItem(this.question, this.answer);
}

const _faqs = <_FaqItem>[
  _FaqItem(
    'What is AcademiaVault?',
    'AcademiaVault is a strategic workspace for ambitious students preparing '
        'for university applications. It brings competition '
        'tracking, a structured profile builder, and AI-assisted coaching '
        'into one platform, instead of forty different websites and '
        'guesswork.',
  ),
  _FaqItem(
    'Is AcademiaVault free?',
    'Yes. The core platform, competition tracking, profile building, and '
        'the Global Student Index, is free for every student. A paid '
        'Strategic tier is planned for students who want deeper, priority '
        'access to the AI Coach, but it is currently waitlist only and no '
        "payments are taken yet. The free tier is not a crippled trial; "
        "it's a genuinely useful product on its own.",
  ),
  _FaqItem(
    'How does the AI Coach work?',
    'The AI Coach gives structured feedback on essays and step-by-step '
        "guidance on competition problems, tailored to your subject areas "
        'and the specific competitions you\'re entering. It draws on your '
        'existing profile so its suggestions stay grounded in your actual '
        'strengths and gaps, rather than generic advice.',
  ),
  _FaqItem(
    'How is the competition data checked?',
    'Each entry is entered by hand from the organiser\'s own official page, '
        'and that page is linked from the entry. Dates change every year, '
        'so entries whose next date has not been published show Next date '
        'to be confirmed. Always confirm on the official page before you '
        'apply.',
  ),
  _FaqItem(
    'How is the university data checked?',
    'University listings are entered by hand from each university\'s own '
        'admissions pages. Application cycles change every year, and some '
        'deadlines show the most recent known cycle, so confirm dates on '
        'the official page before you apply.',
  ),
  _FaqItem(
    'How can my school get involved?',
    "Teachers and school administrators can register interest from the "
        "\"For Schools\" section on the landing page. We're planning to "
        'pilot cohort dashboards and performance reporting with a small '
        'number of schools first, so we can get the experience right '
        'before opening it up more broadly.',
  ),
  _FaqItem(
    'What happens to my data?',
    'Your profile data is stored under your own account and is never sold '
        'to third parties. You control what, if anything, gets shared '
        'publicly through your portfolio link. Full details are in our '
        'Privacy Policy and Trust Center, linked in the footer.',
  ),
  _FaqItem(
    'Is my portfolio public by default?',
    'No. Your profile and portfolio are private by default. You choose '
        'when to generate a public portfolio link to share with teachers, '
        'recommenders, or anyone else, and you can revoke that visibility '
        'at any time.',
  ),
  _FaqItem(
    'How do I get started?',
    "Create a free account, then work through the short onboarding flow — "
        "it asks a handful of questions about your school, curriculum, and "
        'goals so your dashboard and recommendations are relevant from day '
        'one.',
  ),
  _FaqItem(
    'Do I need to be at a particular school or grade level to use it?',
    'No. AcademiaVault is open to any student working toward university '
        "applications, regardless of school or curriculum. We're in early "
        'pilot discussions with Australian International School Sharjah, '
        'but the platform itself is not restricted to them.',
  ),
  _FaqItem(
    "What's the difference between the free and Strategic plans?",
    'The free plan covers competition tracking, profile building, and the '
        'Global Student Index at no cost. The Strategic plan is planned to '
        'add deeper, priority access to AI coaching for students who want '
        'more intensive, ongoing support. The price shown on the landing '
        'page is a planned price, not a current charge.',
  ),
  _FaqItem(
    'How do I cancel or change my plan?',
    'There is nothing to cancel yet. The Strategic tier is currently '
        'waitlist only and no payments are taken. Cancellation terms will '
        'be explained clearly before any paid plan launches.',
  ),
  _FaqItem(
    'Who built AcademiaVault, and can I trust the guidance?',
    'AcademiaVault was built by a Year 12 student who ran into these exact '
        'problems firsthand. Every competition and university entry is '
        'entered by hand rather than auto-generated, and the AI Coach is '
        'a support tool, not a replacement for your own judgement or your '
        "school's counsellors.",
  ),
  _FaqItem(
    'I found an error in the data, or have a feature suggestion — what do '
        'I do?',
    'Send us a message through the Contact Us section on the landing page. '
        'We read every message, and corrections to competition or '
        'university data are usually the fastest thing for us to act on.',
  ),
];

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  int? _expandedIndex;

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
          'Frequently Asked Questions',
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Everything you might want to know before getting '
                    'started.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  for (var i = 0; i < _faqs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FaqTile(
                        item: _faqs[i],
                        expanded: _expandedIndex == i,
                        onTap: () => setState(
                          () => _expandedIndex = _expandedIndex == i ? null : i,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final _FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  const _FaqTile({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: expanded ? AppColors.primary.withAlpha(90) : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.question,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textMuted,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      item.answer,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.75,
                      ),
                    ),
                  ),
                  crossFadeState: expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                  sizeCurve: Curves.easeInOut,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
