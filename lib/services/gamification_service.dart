import 'dart:math';
import 'package:flutter/material.dart';

/// A single earnable app-usage badge (distinct from academic achievements).
class GamificationBadge {
  final String id;
  final String label;
  final String description;
  final IconData icon;

  const GamificationBadge({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
  });
}

const kGamificationBadges = <GamificationBadge>[
  GamificationBadge(
    id: 'first_steps',
    label: 'First Steps',
    description: 'Completed onboarding',
    icon: Icons.flag_rounded,
  ),
  GamificationBadge(
    id: 'getting_started',
    label: 'Getting Started',
    description: 'Logged 3+ items to your profile',
    icon: Icons.rocket_launch_rounded,
  ),
  GamificationBadge(
    id: 'on_track',
    label: 'On Track',
    description: '7 day streak',
    icon: Icons.local_fire_department_rounded,
  ),
  GamificationBadge(
    id: 'dedicated',
    label: 'Dedicated',
    description: '30 day streak',
    icon: Icons.military_tech_rounded,
  ),
  GamificationBadge(
    id: 'well_rounded',
    label: 'Well Rounded',
    description: 'Items in every profile category',
    icon: Icons.hexagon_rounded,
  ),
];

/// Current level + progress toward the next level, derived from [totalXp].
class XpProgress {
  final int level;
  final int xpIntoLevel;
  final int xpForLevel;
  final double progress;

  const XpProgress({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForLevel,
    required this.progress,
  });
}

/// Pure XP/level/streak/badge logic for the app's lightweight gamification
/// layer. Holds no state — callers persist results via [FirestoreService].
abstract final class Gamification {
  static const xpPerAchievement = 10;
  static const xpPerSubject = 10;
  static const xpPerCompetition = 15;
  static const xpPerCoachSession = 20;
  static const xpPerQuickCheck = 10;
  static const xpPerOnboarding = 25;
  static const xpPerLesson = 20;
  static const xpPerQuiz = 15;

  static const streakMilestones = [3, 7, 14, 30];

  // ─── Occasional bonus XP ─────────────────────────────────────────────────
  // A small, infrequent "pleasant surprise" moment — not a scarcity/urgency
  // mechanic. Roughly 1 in 10 XP-earning actions also grants a few bonus XP.
  static const xpBonusSurprise = 5;
  static const _bonusOneInN = 10;
  static final _bonusRand = Random();

  /// Rolls whether this XP-earning action should also grant [xpBonusSurprise].
  /// Purely probabilistic — callers are responsible for capping how often
  /// the resulting bonus is actually applied (e.g. once per session).
  static bool rollBonusXp() => _bonusRand.nextInt(_bonusOneInN) == 0;

  // Level = floor(sqrt(totalXp / 50)) + 1
  static int levelForXp(int totalXp) => sqrt(totalXp / 50).floor() + 1;

  /// XP required to reach the start of [level].
  static int xpFloorForLevel(int level) => 50 * (level - 1) * (level - 1);

  static XpProgress xpProgress(int totalXp) {
    final level = levelForXp(totalXp);
    final floor = xpFloorForLevel(level);
    final nextFloor = xpFloorForLevel(level + 1);
    final span = nextFloor - floor;
    final into = totalXp - floor;
    return XpProgress(
      level: level,
      xpIntoLevel: into,
      xpForLevel: span,
      progress: span == 0 ? 1.0 : (into / span).clamp(0.0, 1.0),
    );
  }

  /// Computes the streak value after an authenticated session on [now],
  /// given the previously stored streak/last-active-date.
  static int computeNewStreak({
    required int currentStreak,
    required DateTime? lastActiveDate,
    required DateTime now,
  }) {
    if (lastActiveDate == null) return 1;
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(
      lastActiveDate.year,
      lastActiveDate.month,
      lastActiveDate.day,
    );
    final daysSince = today.difference(last).inDays;
    if (daysSince <= 0) return currentStreak; // already counted today
    if (daysSince == 1) return currentStreak + 1;
    return 1; // missed a day (or more) — streak resets, today starts a new one
  }

  static Set<String> computeEarnedBadgeIds({
    required bool onboardingDone,
    required int loggedItemCount,
    required int currentStreak,
    required bool wellRounded,
  }) {
    final ids = <String>{};
    if (onboardingDone) ids.add('first_steps');
    if (loggedItemCount >= 3) ids.add('getting_started');
    if (currentStreak >= 7) ids.add('on_track');
    if (currentStreak >= 30) ids.add('dedicated');
    if (wellRounded) ids.add('well_rounded');
    return ids;
  }

  static GamificationBadge? badgeById(String id) {
    for (final b in kGamificationBadges) {
      if (b.id == id) return b;
    }
    return null;
  }
}
