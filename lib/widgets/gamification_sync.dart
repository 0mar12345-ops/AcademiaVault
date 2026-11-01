import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/firestore_service.dart';
import '../services/gamification_service.dart';

/// Shows a small, understated celebratory SnackBar — used for streak
/// milestones, level-ups, and badge unlocks. Uses [scaffoldMessengerKey]
/// rather than `ScaffoldMessenger.of(context)` so it can be called from
/// anywhere, including widgets mounted above their own Scaffold.
void showCelebrationToast(
  String message, {
  IconData icon = Icons.celebration_rounded,
}) {
  scaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.surfaceElevated,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColors.gold.withAlpha(70)),
      ),
    ),
  );
}

// Module-level, not persisted — resets naturally on reload, giving each
// app session its own single shot at the bonus-XP surprise.
bool _bonusXpAwardedThisSession = false;

/// Occasionally (about 1 in 10 calls), also grants a small "bonus XP" as a
/// pleasant surprise after an XP-earning action — capped to once per app
/// session so it can never stack unpredictably. Call right after
/// [FirestoreService.addXp].
Future<void> maybeAwardBonusXp(FirestoreService fs, String uid) async {
  if (_bonusXpAwardedThisSession) return;
  if (!Gamification.rollBonusXp()) return;
  _bonusXpAwardedThisSession = true;
  await fs.addXp(uid, Gamification.xpBonusSurprise);
  showCelebrationToast(
    'Nice — bonus +${Gamification.xpBonusSurprise} XP for that one!',
    icon: Icons.auto_awesome_rounded,
  );
}

/// Mounted once above the authenticated app shell. Reactively:
///  - records daily activity and advances/resets the login streak,
///  - detects and celebrates level-ups and streak milestones (guarded by
///    persisted "last celebrated" fields so a toast never repeats),
///  - computes and awards app-usage badges as their conditions are met.
///
/// Has no UI of its own — it just wraps [child].
class GamificationSync extends ConsumerStatefulWidget {
  final Widget child;
  const GamificationSync({required this.child, super.key});

  @override
  ConsumerState<GamificationSync> createState() => _GamificationSyncState();
}

class _GamificationSyncState extends ConsumerState<GamificationSync> {
  String? _streakCheckedForUid;
  final Set<int> _celebratingLevels = {};
  final Set<String> _awardingBadges = {};

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUidProvider);
    final profile = ref.watch(profileProvider).valueOrNull;

    final subjects = ref.watch(subjectsProvider).valueOrNull ?? const [];
    final achievements =
        ref.watch(achievementsProvider).valueOrNull ?? const [];
    final leadership = ref.watch(leadershipProvider).valueOrNull ?? const [];
    final competitions =
        ref.watch(myCompetitionsProvider).valueOrNull ?? const [];
    final uniApps =
        ref.watch(universityApplicationsProvider).valueOrNull ?? const [];
    final scholarships =
        ref.watch(myScholarshipsProvider).valueOrNull ?? const [];

    if (uid != null && profile != null) {
      if (_streakCheckedForUid != uid) {
        _streakCheckedForUid = uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _syncStreak(uid, profile);
        });
      }

      final level = Gamification.levelForXp(profile.totalXp);
      if (level > profile.lastCelebratedLevel &&
          _celebratingLevels.add(level)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _celebrateLevel(uid, level);
        });
      }

      final loggedItems =
          subjects.length + achievements.length + leadership.length;
      final wellRounded =
          competitions.isNotEmpty &&
          uniApps.isNotEmpty &&
          scholarships.isNotEmpty &&
          subjects.isNotEmpty &&
          achievements.isNotEmpty &&
          leadership.isNotEmpty;
      final qualifying = Gamification.computeEarnedBadgeIds(
        onboardingDone: profile.name.isNotEmpty,
        loggedItemCount: loggedItems,
        currentStreak: profile.currentStreak,
        wellRounded: wellRounded,
      );
      final newlyEarned = <String>[];
      for (final id in qualifying) {
        if (!profile.earnedBadges.contains(id) &&
            !_awardingBadges.contains(id)) {
          _awardingBadges.add(id);
          newlyEarned.add(id);
        }
      }
      if (newlyEarned.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _awardBadges(uid, newlyEarned);
        });
      }
    }

    return widget.child;
  }

  Future<void> _syncStreak(String uid, UserProfile profile) async {
    final now = DateTime.now();
    if (profile.lastActiveDate != null &&
        _isSameDay(profile.lastActiveDate!, now)) {
      return; // already recorded today
    }
    final newStreak = Gamification.computeNewStreak(
      currentStreak: profile.currentStreak,
      lastActiveDate: profile.lastActiveDate,
      now: now,
    );
    final fs = ref.read(firestoreServiceProvider);
    await fs.recordDailyActivity(uid, newStreak: newStreak, activeDate: now);
    if (Gamification.streakMilestones.contains(newStreak) &&
        newStreak > profile.lastCelebratedStreakMilestone) {
      await fs.setLastCelebratedStreakMilestone(uid, newStreak);
      if (mounted) {
        showCelebrationToast(
          '$newStreak day streak! Keep it going.',
          icon: Icons.local_fire_department_rounded,
        );
      }
    }
  }

  Future<void> _celebrateLevel(String uid, int level) async {
    final fs = ref.read(firestoreServiceProvider);
    await fs.setLastCelebratedLevel(uid, level);
    if (mounted) {
      showCelebrationToast(
        "Level up! You're now Level $level.",
        icon: Icons.military_tech_rounded,
      );
    }
  }

  Future<void> _awardBadges(String uid, List<String> ids) async {
    final fs = ref.read(firestoreServiceProvider);
    await fs.awardBadges(uid, ids);
    if (!mounted) return;
    for (final id in ids) {
      final badge = Gamification.badgeById(id);
      if (badge != null) {
        showCelebrationToast('Badge earned: ${badge.label}', icon: badge.icon);
      }
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
