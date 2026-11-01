import 'dart:math' show max;
import '../models/models.dart';

// ─── Result types ─────────────────────────────────────────────────────────────

class ScoreImprovementAction {
  final int points;
  final String description;
  final String? route; // go_router path, e.g. '/matchmaker'
  final String? targetSection; // 'subject' | 'achievement' | 'leadership'

  const ScoreImprovementAction({
    required this.points,
    required this.description,
    this.route,
    this.targetSection,
  });
}

class AchievementScoreResult {
  final int total;
  final int academics; // /20
  final int leadership; // /20
  final int research; // /20
  final int competitions; // /20
  final int community; // /10
  final int portfolio; // /10
  final List<ScoreImprovementAction> improvements;

  const AchievementScoreResult({
    required this.total,
    required this.academics,
    required this.leadership,
    required this.research,
    required this.competitions,
    required this.community,
    required this.portfolio,
    required this.improvements,
  });

  Map<String, dynamic> toMap() => {
    'total': total,
    'academics': academics,
    'leadership': leadership,
    'research': research,
    'competitions': competitions,
    'community': community,
    'portfolio': portfolio,
    'calculatedAt': DateTime.now().millisecondsSinceEpoch,
  };
}

// ─── Calculator ───────────────────────────────────────────────────────────────

abstract final class AchievementScoreCalculator {
  static AchievementScoreResult calculate({
    required UserProfile profile,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) {
    // ── Intermediate metrics needed by multiple scorers ──────────────────────
    final double avgGrade = subjects.isEmpty
        ? 0
        : subjects.map((s) => s.percentage * 100).reduce((a, b) => a + b) /
              subjects.length;

    final int researchCount = _researchItems(achievements);

    final highLevelCount = _highLevelAchievements(achievements);

    final communityCount =
        _communityAchievements(achievements) + _communityRoles(leadership);

    // ── Category scores ──────────────────────────────────────────────────────
    final int ac = _academics(subjects, avgGrade);
    final int le = _leadership(leadership);
    final int re = _research(researchCount);
    final int co = _competitions(competitions, highLevelCount);
    final int cm = _community(communityCount);
    final int po = _portfolio(
      profile,
      subjects,
      achievements,
      leadership,
      competitions,
    );

    final int total = ac + le + re + co + cm + po;

    // ── Improvement actions ──────────────────────────────────────────────────
    final improvements = _improvements(
      academics: ac,
      leadership: le,
      research: re,
      competitions: co,
      community: cm,
      portfolio: po,
      subjects: subjects,
      achievementList: achievements,
      leadershipList: leadership,
      competitionList: competitions,
      profile: profile,
      avgGrade: avgGrade,
      researchCount: researchCount,
      highLevelCount: highLevelCount,
      communityCount: communityCount,
    );

    return AchievementScoreResult(
      total: total,
      academics: ac,
      leadership: le,
      research: re,
      competitions: co,
      community: cm,
      portfolio: po,
      improvements: improvements,
    );
  }

  // ─── Scorers ──────────────────────────────────────────────────────────────

  static int _academics(List<Subject> subjects, double avgGrade) {
    if (subjects.isEmpty) return 0;
    final subjectPts = (subjects.length * 3).clamp(0, 12);
    final gradePts = avgGrade >= 90
        ? 8
        : avgGrade >= 80
        ? 6
        : avgGrade >= 70
        ? 4
        : avgGrade >= 60
        ? 2
        : 0;
    return (subjectPts + gradePts).clamp(0, 20);
  }

  static int _leadership(List<LeadershipRole> leadership) {
    if (leadership.isEmpty) return 0;
    final rolePts = (leadership.length * 5).clamp(0, 15);
    final maxMem = leadership.map((l) => l.memberCount).reduce(max);
    final memberPts = maxMem >= 50
        ? 5
        : maxMem >= 20
        ? 3
        : maxMem >= 5
        ? 1
        : 0;
    return (rolePts + memberPts).clamp(0, 20);
  }

  static int _research(int count) => switch (count) {
    0 => 0,
    1 => 7,
    2 => 14,
    _ => 20,
  };

  static int _competitions(List<MyCompetition> comps, int highLevel) {
    final compPts = (comps.length * 4).clamp(0, 12);
    final achievePts = (highLevel * 4).clamp(0, 8);
    return (compPts + achievePts).clamp(0, 20);
  }

  static int _community(int count) => (count * 5).clamp(0, 10);

  static int _portfolio(
    UserProfile p,
    List<Subject> s,
    List<Achievement> a,
    List<LeadershipRole> l,
    List<MyCompetition> c,
  ) {
    int pts = 0;
    if (p.name.isNotEmpty) pts += 2;
    if (p.yearLevel.isNotEmpty) pts += 1;
    if (p.interests.isNotEmpty) pts += 2;
    if (s.isNotEmpty) pts += 1;
    if (a.isNotEmpty) pts += 1;
    if (l.isNotEmpty) pts += 1;
    if (c.isNotEmpty) pts += 1;
    if (p.school.isNotEmpty || p.curriculum.isNotEmpty) pts += 1;
    return pts.clamp(0, 10);
  }

  // ─── Keyword helpers ──────────────────────────────────────────────────────

  static const _researchKeywords = [
    'research',
    'project',
    'paper',
    'publication',
    'thesis',
    'study',
    'lab',
    'experiment',
    'analysis',
    'investigation',
    'patent',
    'journal',
  ];

  static const _communityKeywords = [
    'volunteer',
    'community',
    'charity',
    'social',
    'impact',
    'service',
    'fundrais',
    'outreach',
    'mentor',
    'ngo',
    'foundation',
  ];

  static const _highLevelKeywords = [
    'winner',
    'award',
    'first',
    'place',
    'finalist',
    'prize',
    'gold',
    'silver',
    'champion',
  ];

  static bool _hasKeyword(String text, List<String> kws) =>
      kws.any((k) => text.toLowerCase().contains(k));

  static int _researchItems(List<Achievement> achievements) => achievements
      .where(
        (a) =>
            _hasKeyword(a.title, _researchKeywords) ||
            _hasKeyword(a.description, _researchKeywords),
      )
      .length;

  static int _highLevelAchievements(List<Achievement> achievements) =>
      achievements
          .where(
            (a) =>
                a.level == 'National' ||
                a.level == 'International' ||
                _hasKeyword(a.title, _highLevelKeywords),
          )
          .length;

  static int _communityAchievements(List<Achievement> achievements) =>
      achievements
          .where(
            (a) =>
                _hasKeyword(a.title, _communityKeywords) ||
                _hasKeyword(a.description, _communityKeywords) ||
                _hasKeyword(a.organization, _communityKeywords),
          )
          .length;

  static int _communityRoles(List<LeadershipRole> leadership) => leadership
      .where(
        (l) =>
            _hasKeyword(l.role, _communityKeywords) ||
            _hasKeyword(l.organization, _communityKeywords),
      )
      .length;

  // ─── Improvement action generator ────────────────────────────────────────

  static List<ScoreImprovementAction> _improvements({
    required int academics,
    required int leadership,
    required int research,
    required int competitions,
    required int community,
    required int portfolio,
    required List<Subject> subjects,
    required List<Achievement> achievementList,
    required List<LeadershipRole> leadershipList,
    required List<MyCompetition> competitionList,
    required UserProfile profile,
    required double avgGrade,
    required int researchCount,
    required int highLevelCount,
    required int communityCount,
  }) {
    final candidates = <ScoreImprovementAction>[];

    // Research
    if (research == 0) {
      candidates.add(
        const ScoreImprovementAction(
          points: 7,
          description:
              'Log a research project, independent study, or paper in Achievements.',
          targetSection: 'achievement',
        ),
      );
    } else if (research < 14) {
      candidates.add(
        const ScoreImprovementAction(
          points: 7,
          description:
              'Add a second research project or publication to unlock more Research points.',
          targetSection: 'achievement',
        ),
      );
    }

    // Competitions (saved)
    if (competitionList.isEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 4,
          description:
              'Register for IYMC, ICSC, or another competition in Matchmaker.',
          route: '/matchmaker',
        ),
      );
    } else if (competitionList.length < 3) {
      candidates.add(
        ScoreImprovementAction(
          points: 4,
          description:
              'Save ${3 - competitionList.length} more competition${3 - competitionList.length > 1 ? 's' : ''} in Matchmaker. Each earns 4 more points.',
          route: '/matchmaker',
        ),
      );
    }

    // High-level achievement bonus
    if (highLevelCount == 0 && achievementList.isNotEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 4,
          description:
              'Log a national or international award to earn a Competition bonus.',
          targetSection: 'achievement',
        ),
      );
    }

    // Leadership
    if (leadershipList.isEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 5,
          description:
              'Add a leadership role - class president, debate captain, or club leader.',
          targetSection: 'leadership',
        ),
      );
    } else if (leadershipList.length < 3) {
      candidates.add(
        const ScoreImprovementAction(
          points: 5,
          description:
              'Log more leadership roles. Up to 3 unlock the full Leadership score.',
          targetSection: 'leadership',
        ),
      );
    }

    // Community
    if (community == 0) {
      candidates.add(
        const ScoreImprovementAction(
          points: 5,
          description:
              'Log a volunteering role or community activity to earn Community Impact points.',
          targetSection: 'leadership',
        ),
      );
    }

    // Academics — subjects
    if (subjects.isEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 12,
          description:
              'Add your academic subjects and grades to unlock up to 20 Academic points.',
          targetSection: 'subject',
        ),
      );
    } else if (subjects.length < 4) {
      final needed = 4 - subjects.length;
      candidates.add(
        ScoreImprovementAction(
          points: needed * 3,
          description:
              'Log $needed more subject${needed > 1 ? 's' : ''}. Each adds 3 points, up to 4 total.',
          targetSection: 'subject',
        ),
      );
    } else if (avgGrade < 80) {
      candidates.add(
        const ScoreImprovementAction(
          points: 2,
          description:
              'Update your grades. An 80%+ average unlocks a 2-point quality bonus.',
          targetSection: 'subject',
        ),
      );
    }

    // Portfolio — interests
    if (profile.interests.isEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 2,
          description:
              'Add your academic interests to your profile to earn 2 Portfolio points.',
        ),
      );
    }

    // Portfolio — school
    if (profile.school.isEmpty && profile.curriculum.isEmpty) {
      candidates.add(
        const ScoreImprovementAction(
          points: 1,
          description:
              'Add your school and curriculum to complete your Portfolio profile.',
        ),
      );
    }

    // Sort by points descending, cap at 4
    candidates.sort((a, b) => b.points.compareTo(a.points));
    return candidates.take(4).toList();
  }
}
