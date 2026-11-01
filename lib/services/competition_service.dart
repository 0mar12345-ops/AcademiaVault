import '../models/models.dart';

/// Mimics a live competition-data API feed.
///
/// Each competition is defined as an annual template (month + day).
/// [getCompetitions] calculates the *next* occurrence from today, so
/// countdowns always reflect the real calendar — no manual date updates needed.
class CompetitionService {
  CompetitionService._();
  static final CompetitionService instance = CompetitionService._();

  // ─── Annual Competition Templates ─────────────────────────────────────────

  static const _templates = [
    _Template(
      name: 'IYMC - Final Round',
      organizer: 'International Youth Math Challenge',
      description:
          'The international final round. Advanced algebra, number theory, and combinatorics at Olympiad level. Awarded to students who passed the pre-final qualification.',
      category: CompetitionCategory.math,
      regMonth: 3,
      regDay: 1,
      regCloseMonth: 6,
      regCloseDay: 15,
      compMonth: 7,
      compDay: 10,
      prize: 'Gold / Silver / Bronze Distinction + Certificate',
      difficulty: 'Advanced',
    ),
    _Template(
      name: 'IPhyC - Open Registration',
      organizer: 'International Physics Competition',
      description:
          'Global online physics competition testing theoretical and applied physics. Open to students worldwide with no national-selection requirement.',
      category: CompetitionCategory.physics,
      regMonth: 5,
      regDay: 1,
      regCloseMonth: 7,
      regCloseDay: 1,
      compMonth: 8,
      compDay: 5,
      prize: 'Gold / Silver / Bronze Medal + International Ranking',
      difficulty: 'Advanced',
    ),
    _Template(
      name: 'John Locke Essay Competition',
      organizer: 'John Locke Institute, Oxford',
      description:
          'Prestigious international essay competition judged by Oxford and Cambridge academics. Categories include Philosophy, Politics, Economics, History, Psychology, and Law.',
      category: CompetitionCategory.essay,
      regMonth: 2,
      regDay: 1,
      regCloseMonth: 6,
      regCloseDay: 5,
      compMonth: 6,
      compDay: 5,
      prize: 'Publication + Oxford Summer School invitation',
      difficulty: 'Elite',
    ),
    _Template(
      name: 'Purple Comet Math Meet',
      organizer: 'Purple Comet! Math Meet',
      description:
          'International team math competition. 30 problems over 60 minutes. Emphasises creative, non-routine problem solving for teams of up to four.',
      category: CompetitionCategory.math,
      compMonth: 4,
      compDay: 22,
      prize: 'Plaques + National and International Rankings',
      difficulty: 'Intermediate',
    ),
    _Template(
      name: 'AMC 10A / 12A',
      organizer: 'Mathematical Association of America',
      description:
          'The gold-standard US mathematics competition. Gateway to AIME, USAMO, and IMO national team selection. Scored 0–150 with answer-penalty on AMC 12.',
      category: CompetitionCategory.math,
      compMonth: 11,
      compDay: 5,
      difficulty: 'Advanced',
    ),
    _Template(
      name: 'USABO Open Exam',
      organizer: 'USA Biolympiad Foundation',
      description:
          'A 50-question multiple-choice exam covering all major areas of biology. Top scorers nationally advance to the Semifinal round.',
      category: CompetitionCategory.science,
      regMonth: 1,
      regDay: 15,
      regCloseMonth: 2,
      regCloseDay: 1,
      compMonth: 2,
      compDay: 10,
      prize: 'National Semifinal invitation',
      difficulty: 'Advanced',
    ),
    _Template(
      name: 'Google Science Fair',
      organizer: 'Google',
      description:
          'Global online science competition open to students aged 13–18. Showcase independent research across any STEM discipline.',
      category: CompetitionCategory.science,
      regMonth: 1,
      regDay: 1,
      regCloseMonth: 4,
      regCloseDay: 1,
      compMonth: 10,
      compDay: 1,
      prize: 'USD \$50,000 scholarship',
      difficulty: 'Advanced',
    ),
    _Template(
      name: 'BPhO AS Physics Challenge',
      organizer: 'British Physics Olympiad',
      description:
          'Written paper for A-Level / pre-university physicists. Strong results lead to an invitation to the BPhO Senior Physics Challenge.',
      category: CompetitionCategory.physics,
      compMonth: 11,
      compDay: 20,
      prize: 'Gold / Silver / Bronze Certificate',
      difficulty: 'Intermediate',
    ),
  ];

  // ─── Public API ───────────────────────────────────────────────────────────

  List<Competition> getCompetitions() {
    final now = DateTime.now();
    return _templates.map((t) => t.toCompetition(now)).toList()
      ..sort((a, b) => a.competitionDate.compareTo(b.competitionDate));
  }

  // ─── Live refresh stub ────────────────────────────────────────────────────
  // In production, replace with an HTTP call to a scraper service or REST API
  // that returns verified deadline updates. The [Competition] model is already
  // fully serialisable, so dropping in an async remote fetch requires no other
  // changes — just swap the return type to Future<List<Competition>>.
}

// ─── Internal template model ──────────────────────────────────────────────────

class _Template {
  final String name;
  final String organizer;
  final String description;
  final CompetitionCategory category;
  // Registration window (optional)
  final int? regMonth;
  final int? regDay;
  final int? regCloseMonth;
  final int? regCloseDay;
  // Competition date
  final int compMonth;
  final int compDay;
  final String? prize;
  final String difficulty;

  const _Template({
    required this.name,
    required this.organizer,
    required this.description,
    required this.category,
    this.regMonth,
    this.regDay,
    this.regCloseMonth,
    this.regCloseDay,
    required this.compMonth,
    required this.compDay,
    this.prize,
    required this.difficulty,
  });

  Competition toCompetition(DateTime now) {
    // Compute the next occurrence of the competition date from today.
    // If the competition already passed this year, roll to next year.
    var compDate = DateTime(now.year, compMonth, compDay);
    if (compDate.isBefore(now.subtract(const Duration(days: 1)))) {
      compDate = DateTime(now.year + 1, compMonth, compDay);
    }

    // Compute registration deadline in the same year as the competition.
    DateTime? regDeadline;
    if (regCloseMonth != null && regCloseDay != null) {
      regDeadline = DateTime(compDate.year, regCloseMonth!, regCloseDay!);
      // If the deadline is after the competition, it belongs to the previous year
      if (regDeadline.isAfter(compDate)) {
        regDeadline = DateTime(compDate.year - 1, regCloseMonth!, regCloseDay!);
      }
    }

    final status = _computeStatus(now, regDeadline, compDate);

    return Competition(
      name: name,
      organizer: organizer,
      description: description,
      category: category,
      categoryKey: category.name,
      status: status,
      registrationDeadline: regDeadline,
      competitionDate: compDate,
      prize: prize,
      difficulty: difficulty,
    );
  }

  static CompetitionStatus _computeStatus(
    DateTime now,
    DateTime? regDeadline,
    DateTime compDate,
  ) {
    if (compDate.isBefore(now)) return CompetitionStatus.completed;
    if (regDeadline == null || regDeadline.isBefore(now)) {
      return CompetitionStatus.upcoming;
    }
    final daysToReg = regDeadline.difference(now).inDays;
    if (daysToReg <= 7) return CompetitionStatus.closingSoon;
    return CompetitionStatus.open;
  }
}
