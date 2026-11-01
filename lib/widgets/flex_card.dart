import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../core/theme.dart';
import '../services/gamification_service.dart';

/// Portrait size the card is rendered at, tuned for Instagram Stories/TikTok
/// (9:16). Capture happens at pixelRatio 3.0, so the exported PNG comes out
/// at 1080x1920 — native story resolution.
const double kFlexCardWidth = 360;
const double kFlexCardHeight = 640;

/// A shareable, on-brand summary card: streak, level/XP, and earned badges.
/// Always renders in the app's dark palette regardless of the viewer's
/// active theme, so the exported image looks the same for everyone —
/// consistent brand identity matters more than matching the app chrome here.
class FlexCard extends StatelessWidget {
  final String displayName;
  final String initials;
  final int currentStreak;
  final int totalXp;
  final List<String> earnedBadges;

  const FlexCard({
    super.key,
    required this.displayName,
    required this.initials,
    required this.currentStreak,
    required this.totalXp,
    required this.earnedBadges,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.dark;
    final xp = Gamification.xpProgress(totalXp);
    final earned = kGamificationBadges
        .where((b) => earnedBadges.contains(b.id))
        .take(6)
        .toList();

    return Container(
      width: kFlexCardWidth,
      height: kFlexCardHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.background, c.surface, c.surfaceElevated],
        ),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -70,
            child: _glowBlob(c.primaryGlow, 200),
          ),
          Positioned(
            bottom: -50,
            left: -60,
            child: _glowBlob(c.tealGlow, 180),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _brandRow(c),
                const Spacer(),
                _avatarAndName(c),
                const SizedBox(height: 20),
                _streakChip(c),
                const SizedBox(height: 18),
                _levelXpBlock(c, xp),
                const SizedBox(height: 20),
                _badgesBlock(c, earned),
                const Spacer(),
                _footer(c),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowBlob(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
    ),
  );

  Widget _brandRow(AppColorPalette c) => Row(
    children: [
      Image.asset('assets/images/app_logo.png', width: 22, height: 22),
      const SizedBox(width: 7),
      Text(
        'AcademiaVault',
        style: TextStyle(
          color: c.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ],
  );

  Widget _avatarAndName(AppColorPalette c) => Row(
    children: [
      Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [c.primary, c.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Text(
          displayName.isEmpty ? 'Student' : displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
      ),
    ],
  );

  Widget _streakChip(AppColorPalette c) {
    final hasStreak = currentStreak > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.goldGlow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.gold.withAlpha(90)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, color: c.gold, size: 20),
          const SizedBox(width: 8),
          Text(
            hasStreak ? '$currentStreak day streak' : 'Ready to start a streak',
            style: TextStyle(
              color: c.goldLight,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelXpBlock(AppColorPalette c, XpProgress xp) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            'LEVEL ${xp.level}',
            style: TextStyle(
              color: c.gold,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const Spacer(),
          Text(
            '${xp.xpIntoLevel}/${xp.xpForLevel} XP',
            style: TextStyle(color: c.textMuted, fontSize: 11),
          ),
        ],
      ),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearPercentIndicator(
          lineHeight: 8,
          percent: xp.progress,
          padding: EdgeInsets.zero,
          barRadius: const Radius.circular(4),
          backgroundColor: c.surfaceBright,
          progressColor: c.gold,
          animation: false,
        ),
      ),
    ],
  );

  Widget _badgesBlock(AppColorPalette c, List<GamificationBadge> earned) {
    if (earned.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border, style: BorderStyle.solid),
        ),
        child: Row(
          children: [
            Icon(
              Icons.military_tech_rounded,
              color: c.textMuted,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Start earning badges',
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: earned
          .map(
            (b) => Container(
              width: 96,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: c.goldGlow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.gold.withAlpha(70)),
              ),
              child: Column(
                children: [
                  Icon(b.icon, color: c.goldLight, size: 20),
                  const SizedBox(height: 6),
                  Text(
                    b.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _footer(AppColorPalette c) => Center(
    child: Text(
      'academiavault.com',
      style: TextStyle(
        color: c.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    ),
  );
}
