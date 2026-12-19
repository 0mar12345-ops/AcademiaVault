import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import '../core/ai_models.dart';
import '../models/models.dart';

/// Sends ONE Gemini call with all universities batched in a single prompt,
/// returning a JSON array with one result per university.
class UniversityMatchService {
  UniversityMatchService._();
  static final UniversityMatchService instance = UniversityMatchService._();

  static const kDefaultUniversities = [
    'MBZUAI',
    'Khalifa University',
    'NYU Abu Dhabi',
    'American University of Sharjah',
    'University of Birmingham Dubai',
    'Heriot-Watt University Dubai',
    'Sorbonne Abu Dhabi',
    'University of Toronto',
  ];

  late final GenerativeModel _model =
      FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance).generativeModel(
        model: kGeminiModel,
        systemInstruction: Content.system(_kSystemPrompt),
      );

  // ─── Public API ───────────────────────────────────────────────────────────

  Future<UniversityMatchReport> runAnalysis({
    required List<String> universities,
    required UserProfile profile,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required List<LorToken> lorTokens,
    List<String> customUniversities = const [],
  }) async {
    final prompt = _buildPrompt(
      universities: universities,
      profile: profile,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
      lorTokens: lorTokens,
    );

    final response = await _model.generateContent([Content.text(prompt)]);
    final rawText = response.text ?? '[]';

    final clean = rawText
        .replaceAll(RegExp(r'```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'```\s*', multiLine: true), '')
        .trim();

    final jsonList = jsonDecode(clean) as List<dynamic>;

    final results =
        jsonList
            .map(
              (e) => UniversityMatchResult.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList()
          ..sort((a, b) => b.readinessScore.compareTo(a.readinessScore));

    return UniversityMatchReport(
      results: results,
      customUniversities: customUniversities,
      generatedAt: DateTime.now(),
    );
  }

  // ─── Prompt builder ───────────────────────────────────────────────────────

  String _buildPrompt({
    required List<String> universities,
    required UserProfile profile,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required List<LorToken> lorTokens,
  }) {
    final subjectData = subjects
        .map(
          (s) => {
            'subject': s.name,
            'grade': s.grade,
            'score': '${s.score}/${s.maxScore}',
          },
        )
        .toList();

    final achievementData = achievements
        .map(
          (a) => {
            'title': a.title,
            'organization': a.organization,
            'level': a.level,
            'description': a.description,
          },
        )
        .toList();

    final leadershipData = leadership
        .map(
          (l) => {
            'role': l.role,
            'organization': l.organization,
            'period': l.period,
            'memberCount': l.memberCount,
          },
        )
        .toList();

    final competitionData = competitions
        .map(
          (c) => {
            'name': c.name,
            'category': c.categoryKey,
            'status': c.isPast ? 'completed' : 'registered',
          },
        )
        .toList();

    return '''
UNIVERSITIES TO EVALUATE (one result required per university):
${universities.map((u) => '- $u').join('\n')}

STUDENT PROFILE:
- Name: ${profile.name}
- Year Level: ${profile.yearLevel}
- Curriculum: ${profile.curriculum}
- School: ${profile.school.isEmpty ? 'Not specified' : profile.school}
- Interests: ${profile.interests.isEmpty ? 'None listed' : profile.interests.join(', ')}
${profile.gciScore != null ? '- GCI Score: ${profile.gciScore}/1000' : ''}

SUBJECTS (${subjects.length}):
${jsonEncode(subjectData)}

ACHIEVEMENTS (${achievements.length}):
${jsonEncode(achievementData)}

LEADERSHIP & ACTIVITIES (${leadership.length}):
${jsonEncode(leadershipData)}

COMPETITIONS (${competitions.length}):
${jsonEncode(competitionData)}

LETTERS OF RECOMMENDATION:
- Approved: ${lorTokens.where((l) => l.isApproved).length}
- Pending: ${lorTokens.where((l) => !l.isApproved && !l.isGenerating).length}

Evaluate the student's profile against EACH university listed above. Return ONLY the JSON array — no markdown, no explanation.
''';
  }

  // ─── System prompt ────────────────────────────────────────────────────────

  static const _kSystemPrompt = '''
You are an expert university admissions strategist with deep knowledge of admission criteria, academic culture, and student profile expectations at universities worldwide. You have special expertise in UAE universities and internationally recognised institutions.

You will receive a student's complete academic profile and a list of universities. For EACH university, evaluate how well the student's profile matches that institution's known admission expectations and academic priorities.

Respond with ONLY a valid JSON array — no markdown fences, no preamble, no explanations. One object per university, in this exact structure:

[
  {
    "universityName": "exact university name as provided in input",
    "readinessScore": integer 0 to 100,
    "strengths": ["strength 1", "strength 2"],
    "gaps": ["gap 1", "gap 2"],
    "nextStep": "single most impactful action specific to this university"
  }
]

Scoring rules:
- 80-100: Strong applicant — profile meets or exceeds typical admitted student criteria
- 60-79: Competitive but gaps exist — could be admitted with targeted improvements
- 0-59: Significant weaknesses — unlikely to be admitted without major improvements
- Be honest and calibrated — do not inflate scores

Quality rules:
- strengths: 2-3 items max; reference actual data from the profile (real subjects, competition names, achievement levels, leadership roles)
- gaps: 2-3 items max; specify what this university typically expects that is missing or weak
- nextStep: must be specific to this university — not generic. Example: "Submit a research abstract to MBZUAI's undergraduate program to demonstrate AI interest" rather than "Do more research."
- If the student has very little data (< 2 subjects, 0 achievements, 0 competitions), scores should be 5-30 and gaps should reflect the missing profile data

Institution-specific guidance:
- MBZUAI: Research-focused AI university — weight AI/math competitions, research experience, and STEM performance heavily
- Khalifa University: Engineering/technology focus — weight STEM grades, technical projects, competition results
- NYU Abu Dhabi: Holistic liberal arts — weight breadth of interests, essay skills, intellectual curiosity, global perspective
- American University of Sharjah: UAE context — weight curriculum (CBSE/British/IB), community engagement, leadership
- Heriot-Watt University Dubai: Applied sciences/engineering — weight technical grades and practical projects
- University of Birmingham Dubai: British-standard — weight A-level equivalents, predicted grades, personal statement quality
- Sorbonne Abu Dhabi: French-influenced humanities — weight language skills (French/Arabic), arts and humanities engagement
- University of Toronto: Research-intensive, globally competitive — weight top-tier grades, research exposure, strong extracurriculars

Return exactly one JSON object per university in the input list. The array length must equal the number of universities listed.
''';
}
