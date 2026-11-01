import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
          'About AcademiaVault',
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
                  // ── Logo mark ────────────────────────────────────────────
                  Image.asset(
                    'assets/images/app_logo.png',
                    width: 52,
                    height: 52,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.shield_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Title ────────────────────────────────────────────────
                  Text(
                    'AcademiaVault',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Built by a student, for students.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 48),
                  const _Divider(),
                  const SizedBox(height: 40),

                  // ── Origin story ─────────────────────────────────────────
                  const _SectionLabel('Where it started'),
                  const SizedBox(height: 16),
                  Text(
                    'AcademiaVault was built by a Year 12 student at AIS '
                    'Sharjah who kept running into the same problem: no '
                    'single platform existed for ambitious students '
                    'preparing for elite competitions and university '
                    'applications.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.85,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Finding the right competitions meant manually checking '
                    '40+ different websites. Getting meaningful feedback on '
                    'essays meant paying for private tutoring or hoping a '
                    'teacher had time. Understanding what top universities '
                    'actually look for was mostly guesswork, unless you '
                    'could afford a consultant charging thousands of dollars.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.85,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(60),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(12),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Text(
                      '"The answer shouldn\'t be \'be lucky enough to '
                      'afford good guidance.\' It should be built into a '
                      'tool that every serious student can access."',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.75,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  const _Divider(),
                  const SizedBox(height: 40),

                  // ── Mission ──────────────────────────────────────────────
                  const _SectionLabel('Our mission'),
                  const SizedBox(height: 16),
                  Text(
                    'Make elite-level academic strategy accessible to every '
                    'ambitious student, not just those who can afford '
                    'private consultants.',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.55,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'AcademiaVault gives students a structured workspace to '
                    'track competitions, build their profile deliberately, '
                    'and prepare for university applications with the same '
                    'quality of guidance that was previously only available '
                    'to a privileged few.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.85,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "We're early. The platform is being shaped by real "
                    'students at real schools. But the problem is genuine, '
                    'and we\'re committed to solving it.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.85,
                    ),
                  ),

                  const SizedBox(height: 40),
                  const _Divider(),
                  const SizedBox(height: 40),

                  // ── What we're building ──────────────────────────────────
                  const _SectionLabel('What we\'re building'),
                  const SizedBox(height: 20),
                  ...[
                    (
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.amber,
                      glow: AppColors.amberGlow,
                      title: 'Competition tracking that actually works',
                      body:
                          'Verified deadlines, past results, and match '
                          'scores, for international competitions across '
                          'every major subject area.',
                    ),
                    (
                      icon: Icons.analytics_outlined,
                      color: AppColors.teal,
                      glow: AppColors.tealGlow,
                      title: 'A strategic profile picture',
                      body:
                          'Your achievement score, competitive ranking, '
                          'and a clear view of exactly what to do next to '
                          'strengthen your university application.',
                    ),
                    (
                      icon: Icons.chat_bubble_outline_rounded,
                      color: AppColors.violet,
                      glow: AppColors.violetGlow,
                      title: 'Real coaching at zero cost',
                      body:
                          'Structured feedback on essays, step-by-step '
                          'problem guidance, and competition preparation, '
                          'available to every student on the platform.',
                    ),
                  ].map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: item.glow,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                item.icon,
                                color: item.color,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.body,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  const _Divider(),
                  const SizedBox(height: 40),

                  // ── Contact ──────────────────────────────────────────────
                  const _SectionLabel('Get in touch'),
                  const SizedBox(height: 16),
                  Text(
                    'We read every message.',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Whether you have feedback, a bug report, a school '
                    'partnership inquiry, or just want to tell us what '
                    'competitions you\'d like to see on the platform, '
                    'reach out.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGlow,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            Icons.mail_outline_rounded,
                            color: AppColors.primaryLight,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'hello@academiavault.com',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClickableCursor(
                    child: GestureDetector(
                      onTap: () => context.push('/trust'),
                      child: Row(
                        children: [
                          Text(
                            'Read our Privacy & Trust Center',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                            size: 14,
                          ),
                        ],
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

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: AppColors.primary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Divider(color: AppColors.border, height: 1);
}
