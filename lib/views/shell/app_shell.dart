import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../providers/auth_provider.dart';
import '../../utils/profile_display.dart';
import '../dashboard/dashboard_screen.dart';
import '../matchmaker/matchmaker_screen.dart';
import '../scholarships/scholarships_screen.dart';
import '../ai_coach/ai_coach_screen.dart';
import '../syndicates/syndicates_screen.dart';
import '../../widgets/gamification_sync.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/guided_tour.dart';
import '../../widgets/noise_overlay.dart';

GlobalKey? _tourKeyForNavPath(String path) {
  switch (path) {
    case '/strategy':
      return TourKeys.strategyNavItem;
    case '/matchmaker':
      return TourKeys.matchmakerNavItem;
    case '/scholarships':
      return TourKeys.scholarshipsNavItem;
    default:
      return null;
  }
}

class _NavItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

const _navItems = [
  _NavItem(
    path: '/dashboard',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'My Profile',
  ),
  _NavItem(
    path: '/strategy',
    icon: Icons.insights_outlined,
    activeIcon: Icons.insights_rounded,
    label: 'Strategy Hub',
  ),
  _NavItem(
    path: '/matchmaker',
    icon: Icons.calendar_today_outlined,
    activeIcon: Icons.calendar_month_rounded,
    label: 'Matchmaker',
  ),
  _NavItem(
    path: '/scholarships',
    icon: Icons.school_outlined,
    activeIcon: Icons.school_rounded,
    label: 'Scholarships',
  ),
  _NavItem(
    path: '/coach',
    icon: Icons.psychology_outlined,
    activeIcon: Icons.psychology_rounded,
    label: 'Coach',
  ),
  _NavItem(
    path: '/syndicates',
    icon: Icons.group_outlined,
    activeIcon: Icons.group_rounded,
    label: 'Syndicates',
  ),
];

// All screens are held alive in the IndexedStack — state is never lost on tab switch.
const _indexedScreens = [
  DashboardScreen(),
  StrategyHubScreen(),
  MatchmakerScreen(),
  ScholarshipsScreen(),
  AICoachScreen(),
  SyndicatesScreen(),
];

int _indexForPath(String path) {
  final i = _navItems.indexWhere((n) => path.startsWith(n.path));
  return i < 0 ? 0 : i;
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final location = GoRouterState.of(context).uri.path;
    final activeIndex = _indexForPath(location);

    return GuidedTourSync(
      child: GamificationSync(
        child: width >= 800
            ? _WideShell(activeIndex: activeIndex, location: location)
            : _NarrowShell(activeIndex: activeIndex),
      ),
    );
  }
}

class _WideShell extends StatelessWidget {
  final int activeIndex;
  final String location;

  const _WideShell({required this.activeIndex, required this.location});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Row(
            children: [
              _Sidebar(location: location),
              Expanded(
                child: IndexedStack(
                  index: activeIndex,
                  children: _indexedScreens,
                ),
              ),
            ],
          ),
          const Positioned.fill(child: NoiseOverlay()),
        ],
      ),
    );
  }
}

class _NarrowShell extends StatelessWidget {
  final int activeIndex;

  const _NarrowShell({required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          IndexedStack(index: activeIndex, children: _indexedScreens),
          const Positioned.fill(child: NoiseOverlay()),
        ],
      ),
      bottomNavigationBar: _BottomBar(activeIndex: activeIndex),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String location;

  const _Sidebar({required this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/app_logo.png',
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.shield_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'AcademiaVault',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                ..._navItems.map((item) {
                  final isActive = location.startsWith(item.path);
                  final tourKey = _tourKeyForNavPath(item.path);
                  final sidebarItem = _SidebarItem(
                    item: item,
                    isActive: isActive,
                  );
                  return tourKey != null
                      ? KeyedSubtree(key: tourKey, child: sidebarItem)
                      : sidebarItem;
                }),
                _SidebarExternalLink(
                  icon: Icons.public_outlined,
                  label: 'University Directory',
                  onTap: () => context.push('/universities'),
                ),
                _SidebarExternalLink(
                  icon: Icons.quiz_outlined,
                  label: 'Quizzes',
                  onTap: () => context.push('/quizzes'),
                ),
                _SidebarExternalLink(
                  icon: Icons.menu_book_outlined,
                  label: 'Lessons',
                  onTap: () => context.push('/lessons'),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(padding: const EdgeInsets.all(16), child: _UserTile()),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;

  const _SidebarItem({required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.go(item.path),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryGlow : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? AppColors.primary.withAlpha(60)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isActive ? item.activeIcon : item.icon,
                size: 20,
                color: isActive ? AppColors.primaryLight : AppColors.textMuted,
              ),
              const SizedBox(width: 12),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarExternalLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SidebarExternalLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textMuted),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final UserProfile? profile = profileAsync.valueOrNull;
    final user = ref.watch(authStateProvider).valueOrNull;
    final isLoading = profileAsync.isLoading && !profileAsync.hasValue;
    final streak = profile?.currentStreak ?? 0;

    final displayName = resolveDisplayName(profile: profile, user: user);
    final initials = initialsFor(displayName);
    // Reads the same entitlement-based plan provider the Settings banner
    // uses, so the two never disagree. Previously hardcoded to the literal
    // string 'EXPLORER' with no provider read at all, which is why a
    // Strategic account still saw "EXPLORER" here while Settings correctly
    // showed "You're on the Strategic plan."
    final isPaidPlan =
        ref.watch(entitlementPlanProvider).valueOrNull == 'strategic';
    final yearLine = [
      if (profile?.curriculum.isNotEmpty == true) profile!.curriculum,
      if (profile?.yearLevel.isNotEmpty == true) profile!.yearLevel,
    ].join(' ');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLoading)
                  Container(
                    width: 90,
                    height: 13,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBright,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                else
                  Text(
                    displayName,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    if (yearLine.isNotEmpty)
                      Flexible(
                        child: Text(
                          yearLine,
                          style: Theme.of(context).textTheme.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isPaidPlan ? AppColors.primary : AppColors.gold)
                                .withAlpha(18),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color:
                              (isPaidPlan
                                      ? AppColors.primary
                                      : AppColors.gold)
                                  .withAlpha(70),
                        ),
                      ),
                      child: Text(
                        isPaidPlan ? 'STRATEGIC' : 'EXPLORER',
                        style: TextStyle(
                          color: isPaidPlan
                              ? AppColors.primary
                              : AppColors.gold,
                          fontSize: 7,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                if (streak > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 11,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '$streak day streak',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int activeIndex;

  const _BottomBar({required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final isActive = index == activeIndex;
              final tourKey = _tourKeyForNavPath(item.path);
              final bottomItem = ClickableCursor(
                child: GestureDetector(
                  onTap: () => context.go(item.path),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primaryGlow
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? item.activeIcon : item.icon,
                          size: 22,
                          color: isActive
                              ? AppColors.primaryLight
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isActive
                                ? AppColors.primaryLight
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return tourKey != null
                  ? KeyedSubtree(key: tourKey, child: bottomItem)
                  : bottomItem;
            }),
          ),
        ),
      ),
    );
  }
}
