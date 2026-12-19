import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import '../core/ai_models.dart';
import '../models/models.dart';
import 'achievement_score_calculator.dart';

class SimulatorService {
  SimulatorService._();
  static final SimulatorService instance = SimulatorService._();

  late final GenerativeModel _model =
      FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance).generativeModel(
        model: kGeminiModel,
        systemInstruction: Content.system(_kSystemPrompt),
      );

  // ─── Scenario generator (deterministic, no Gemini) ───────────────────────

  static List<String> generateScenarios({
    required AchievementScoreResult score,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) {
    final out = <String>[];

    // Research
    if (score.research == 0) {
      out.add('Publish a research paper or independent study report');
    } else if (score.research == 7) {
      out.add('Complete a second research project or publication');
    }

    // Competitions
    if (competitions.isEmpty) {
      out.add(
        'Enter and complete the International Youth Math Challenge (IYMC)',
      );
    } else if (score.competitions < 12) {
      out.add('Win a Bronze medal at a national competition');
    }

    // High-level achievement bonus
    final hasHighLevel = achievements.any(
      (a) => a.level == 'National' || a.level == 'International',
    );
    if (!hasHighLevel && achievements.isNotEmpty) {
      out.add('Reach the national level in any academic competition');
    }

    // Leadership
    if (leadership.isEmpty) {
      out.add('Become House Captain or start a school club');
    } else if (leadership.length < 3) {
      out.add('Take on a second leadership role at school');
    }

    // Community
    if (score.community == 0) {
      out.add('Complete 40+ hours of volunteering at a community organisation');
    }

    // Academics
    if (subjects.isEmpty) {
      out.add('Log all academic subjects and current grades');
    } else {
      final avg =
          subjects.map((s) => s.percentage * 100).reduce((a, b) => a + b) /
          subjects.length;
      if (avg < 80) {
        out.add('Raise average grade to 85%+');
      } else if (subjects.length < 4) {
        out.add('Enrol in and log 2 more academic subjects');
      }
    }

    // Creative cross-category options
    out.add('Enter the John Locke Institute Essay Competition');
    if (out.length < 7) {
      out.add('Complete a certified online course (Coursera or edX)');
    }

    return out.take(8).toList();
  }

  // ─── Simulation (one Gemini call per tap) ────────────────────────────────

  Future<SimulationResult> simulate({
    required List<String> scenarios,
    required AchievementScoreResult currentScore,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) async {
    final prompt = _buildPrompt(
      scenarios: scenarios,
      currentScore: currentScore,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
    );

    final response = await _model.generateContent([Content.text(prompt)]);
    final rawText = response.text ?? '{}';

    final clean = rawText
        .replaceAll(RegExp(r'```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'```\s*', multiLine: true), '')
        .trim();

    return SimulationResult.fromMap(jsonDecode(clean) as Map<String, dynamic>);
  }

  // ─── Prompt builder ───────────────────────────────────────────────────────

  String _buildPrompt({
    required List<String> scenarios,
    required AchievementScoreResult currentScore,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) {
    // Derive the research tier label from score
    final researchTier = currentScore.research == 0
        ? '0 items = 0 pts'
        : currentScore.research == 7
        ? '1 item = 7 pts'
        : currentScore.research == 14
        ? '2 items = 14 pts'
        : '3+ items = 20 pts';

    final avgGrade = subjects.isEmpty
        ? 0.0
        : subjects.map((s) => s.percentage * 100).reduce((a, b) => a + b) /
              subjects.length;

    final maxMembers = leadership.isEmpty
        ? 0
        : leadership.fold(0, (m, l) => l.memberCount > m ? l.memberCount : m);

    final highLevel = achievements
        .where((a) => a.level == 'National' || a.level == 'International')
        .length;

    return '''
CURRENT SCORE BREAKDOWN:
- Academics:       ${currentScore.academics}/20  (${subjects.length} subjects, avg grade ${avgGrade.toStringAsFixed(1)}%)
- Leadership:      ${currentScore.leadership}/20  (${leadership.length} roles, max $maxMembers members in any role)
- Research:        ${currentScore.research}/20   ($researchTier)
- Competitions:    ${currentScore.competitions}/20  (${competitions.length} saved, $highLevel national/international awards)
- Community Impact: ${currentScore.community}/10
- Portfolio Quality: ${currentScore.portfolio}/10
- CURRENT TOTAL:   ${currentScore.total}/100

HYPOTHETICAL SCENARIOS (apply ALL simultaneously):
${scenarios.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}

Using the scoring formula provided, calculate the exact new score if the student accomplishes all of these scenarios. Return only the JSON object.
''';
  }

  // ─── System prompt ────────────────────────────────────────────────────────

  static const _kSystemPrompt = r'''
You are a precise scoring simulator for the AcademiaVault Achievement Score (max 100 points). Your job is to calculate exactly how a student's score would change if they accomplish specific hypothetical scenarios.

EXACT SCORING FORMULA:

Academics (max 20):
  subjectPts = min(subjectCount × 3, 12)
  gradePts   = avgGrade >= 90% → 8 | >= 80% → 6 | >= 70% → 4 | >= 60% → 2 | <60% → 0
  score      = min(subjectPts + gradePts, 20)

Leadership (max 20):
  rolePts   = min(roleCount × 5, 15)
  memberPts = maxMembers >= 50 → 5 | >= 20 → 3 | >= 5 → 1 | <5 → 0
  score     = min(rolePts + memberPts, 20)

Research (max 20, tier-based):
  0 items → 0 pts | 1 item → 7 pts | 2 items → 14 pts | 3+ items → 20 pts
  Research items = achievements whose title/description contains any of:
  research, project, paper, publication, thesis, study, lab, experiment, analysis, investigation, patent, journal
  Adding an essay competition entry counts as +1 research item.

Competitions (max 20):
  compPts    = min(savedComps × 4, 12)
  achievePts = min(highLevelAwards × 4, 8)
  score      = min(compPts + achievePts, 20)
  High-level = National or International level, or title contains: winner, award, first, place, finalist, prize, gold, silver, champion
  Registering a new competition adds to savedComps. Winning a medal adds to highLevelAwards.

Community Impact (max 10):
  score = min(communityItems × 5, 10)
  Community items = achievements/roles containing: volunteer, community, charity, social, impact, service, fundrais, outreach, mentor, ngo, foundation

Portfolio Quality (max 10):
  name=2, yearLevel=1, interests=2, subjects_exist=1, achievements_exist=1, leadership_exist=1, competitions_exist=1, school/curriculum=1

RULES:
- All scores are capped at their category maximums
- projectedTotal = currentTotal + sum of all positive deltas (not exceeding 100)
- Only include categories where delta > 0
- Be precise — calculate using the exact formula above
- An essay competition entry (John Locke, etc.) counts as +1 research item AND +1 competition saved
- Completing a certified online course adds +1 achievement (subject to keyword matching)
- "Raise average grade to X%" changes the gradePts component of Academics
- Adding leadership roles changes rolePts; member count affects memberPts

Return ONLY valid JSON (no markdown fences, no preamble):
{
  "currentTotal": <integer>,
  "projectedTotal": <integer>,
  "categoryDeltas": [
    {
      "category": "<Academics | Leadership | Research | Competitions | Community Impact | Portfolio Quality>",
      "currentScore": <integer>,
      "projectedScore": <integer — capped at max>,
      "delta": <integer — projectedScore minus currentScore>,
      "explanation": "<one precise sentence stating the calculation>"
    }
  ],
  "combinedExplanation": "<one sentence summarising the total impact>"
}
''';
}
