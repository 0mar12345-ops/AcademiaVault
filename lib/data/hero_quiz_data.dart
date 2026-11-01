import 'package:flutter/material.dart';

/// The four profile types the landing-page hero quiz can resolve to.
/// Declaration order doubles as tie-break priority: if two types tie for
/// the most answers, whichever appears first here wins.
enum HeroQuizProfileType { competitor, scholar, strategist, allRounder }

class HeroQuizProfile {
  final HeroQuizProfileType type;
  final String name;
  final String slug;
  final String description;
  final IconData icon;

  const HeroQuizProfile({
    required this.type,
    required this.name,
    required this.slug,
    required this.description,
    required this.icon,
  });
}

const List<HeroQuizProfile> kHeroQuizProfiles = [
  HeroQuizProfile(
    type: HeroQuizProfileType.competitor,
    name: 'The Competitor',
    slug: 'competitor',
    description:
        "You're energized by head-to-head challenges and clear rankings — "
        "nothing motivates you like knowing exactly where you stand. "
        "AcademiaVault tracks every competition deadline and shows your "
        "live standing against peers, so you always know what to chase "
        "next.",
    icon: Icons.emoji_events_rounded,
  ),
  HeroQuizProfile(
    type: HeroQuizProfileType.scholar,
    name: 'The Scholar',
    slug: 'scholar',
    description:
        'You go deep, not wide — real understanding and research matter '
        'more to you than trophies. AcademiaVault helps you build a body '
        'of academic work that speaks for itself, from research projects '
        'to a university-ready portfolio.',
    icon: Icons.auto_stories_rounded,
  ),
  HeroQuizProfile(
    type: HeroQuizProfileType.strategist,
    name: 'The Strategist',
    slug: 'strategist',
    description:
        'You think in years, not weeks — every activity is a deliberate '
        'move toward a bigger picture. AcademiaVault gives you the '
        'long-range view: a portfolio, a timeline, and an AI coach that '
        'helps you plan the next two years, not just the next deadline.',
    icon: Icons.insights_rounded,
  ),
  HeroQuizProfile(
    type: HeroQuizProfileType.allRounder,
    name: 'The All-Rounder',
    slug: 'all-rounder',
    description:
        "You don't want to specialize — you want to stay strong across "
        'academics, competitions, and everything in between. '
        'AcademiaVault keeps your whole profile in view at once, so '
        "nothing you're building gets neglected while you focus "
        'elsewhere.',
    icon: Icons.hub_rounded,
  ),
];

HeroQuizProfile heroQuizProfileFor(HeroQuizProfileType type) =>
    kHeroQuizProfiles.firstWhere((p) => p.type == type);

class HeroQuizOption {
  final String label;
  final HeroQuizProfileType type;
  const HeroQuizOption({required this.label, required this.type});
}

class HeroQuizQuestion {
  final String prompt;
  final List<HeroQuizOption> options;
  const HeroQuizQuestion({required this.prompt, required this.options});
}

const List<HeroQuizQuestion> kHeroQuizQuestions = [
  HeroQuizQuestion(
    prompt:
        "A new competition or opportunity comes up. What's your first "
        'instinct?',
    options: [
      HeroQuizOption(
        label:
            'Check the rankings — I want to know who else is competing.',
        type: HeroQuizProfileType.competitor,
      ),
      HeroQuizOption(
        label: 'Look up which universities or professors care about it.',
        type: HeroQuizProfileType.scholar,
      ),
      HeroQuizOption(
        label: 'See how it fits into my long-term plan and portfolio.',
        type: HeroQuizProfileType.strategist,
      ),
      HeroQuizOption(
        label: "Weigh it against everything else I'm already doing.",
        type: HeroQuizProfileType.allRounder,
      ),
    ],
  ),
  HeroQuizQuestion(
    prompt: 'What does "success" look like to you right now?',
    options: [
      HeroQuizOption(
        label: 'Winning — placing at nationals, topping a leaderboard.',
        type: HeroQuizProfileType.competitor,
      ),
      HeroQuizOption(
        label: 'Mastering a subject deeply enough to do real research.',
        type: HeroQuizProfileType.scholar,
      ),
      HeroQuizOption(
        label:
            'Having a portfolio so strong my application builds itself.',
        type: HeroQuizProfileType.strategist,
      ),
      HeroQuizOption(
        label: 'Staying well-rounded across academics, activities, and '
            'life.',
        type: HeroQuizProfileType.allRounder,
      ),
    ],
  ),
  HeroQuizQuestion(
    prompt: 'How do you actually spend your free study time?',
    options: [
      HeroQuizOption(
        label: 'Practicing for whatever competition is coming up next.',
        type: HeroQuizProfileType.competitor,
      ),
      HeroQuizOption(
        label: 'Reading and going deeper on subjects that fascinate me.',
        type: HeroQuizProfileType.scholar,
      ),
      HeroQuizOption(
        label: 'Planning out my next two or three years of moves.',
        type: HeroQuizProfileType.strategist,
      ),
      HeroQuizOption(
        label: 'A little bit of everything, depending on the week.',
        type: HeroQuizProfileType.allRounder,
      ),
    ],
  ),
];

/// Whichever type has the most selections wins; ties are broken by
/// [HeroQuizProfileType] declaration order (competitor > scholar >
/// strategist > allRounder).
HeroQuizProfileType computeHeroQuizResult(List<HeroQuizProfileType> answers) {
  final tally = <HeroQuizProfileType, int>{};
  for (final answer in answers) {
    tally[answer] = (tally[answer] ?? 0) + 1;
  }
  var winner = HeroQuizProfileType.competitor;
  var bestCount = -1;
  for (final type in HeroQuizProfileType.values) {
    final count = tally[type] ?? 0;
    if (count > bestCount) {
      bestCount = count;
      winner = type;
    }
  }
  return winner;
}
