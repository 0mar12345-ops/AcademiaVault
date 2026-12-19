import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import '../core/ai_models.dart';
import '../models/models.dart';

/// Runs a single-shot Gemini audit of the student's complete Vault profile
/// against a target university and program.
///
/// Uses the same Firebase AI Logic backend as AiCoachService — no client-side
/// API key required. generateContent (non-streaming) is used because the
/// response is structured JSON that must be parsed in full.
class ShieldService {
  ShieldService._();
  static final ShieldService instance = ShieldService._();

  late final GenerativeModel _model =
      FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance).generativeModel(
        model: kGeminiModel,
        systemInstruction: Content.system(_kSystemPrompt),
      );

  Future<ShieldAnalysis> runAnalysis({
    required String target,
    required UserProfile profile,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required List<LorToken> lorTokens,
  }) async {
    final prompt = _buildPrompt(
      target: target,
      profile: profile,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
      lorTokens: lorTokens,
    );

    final response = await _model.generateContent([Content.text(prompt)]);
    final rawText = response.text ?? '{}';

    // Strip markdown fences Gemini sometimes adds despite instructions.
    final clean = rawText
        .replaceAll(RegExp(r'```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'```\s*', multiLine: true), '')
        .trim();

    final json = jsonDecode(clean) as Map<String, dynamic>;

    return ShieldAnalysis(
      universityName: json['universityName'] as String? ?? target,
      programName: json['programName'] as String? ?? '',
      overallStatus: json['overallStatus'] as String? ?? 'CAUTION',
      checklist: (json['checklist'] as List<dynamic>? ?? [])
          .map(
            (e) => ShieldChecklistItem.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      narrativeCoherencyScore: json['narrativeCoherencyScore'] as int? ?? 50,
      narrativeGap: json['narrativeGap'] as String?,
      topPriorityAction: json['topPriorityAction'] as String? ?? '',
      timestamp: DateTime.now(),
    );
  }

  // ─── Prompt builder ───────────────────────────────────────────────────────

  String _buildPrompt({
    required String target,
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
            'percentage': '${(s.percentage * 100).toStringAsFixed(1)}%',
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
            'year': a.date.year,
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
            'deadline':
                '${c.deadline.year}-'
                '${c.deadline.month.toString().padLeft(2, '0')}-'
                '${c.deadline.day.toString().padLeft(2, '0')}',
          },
        )
        .toList();

    final lorData = lorTokens
        .map((l) => {'teacher': l.teacherName, 'status': l.status})
        .toList();

    return '''
TARGET: $target

PROFILE:
- Name: ${profile.name}
- Year Level: ${profile.yearLevel}
- Curriculum: ${profile.curriculum}
- School: ${profile.school.isEmpty ? 'Not specified' : profile.school}
- Interests: ${profile.interests.isEmpty ? 'None listed' : profile.interests.join(', ')}
${profile.gciScore != null ? '- GCI Score: ${profile.gciScore}/1000' : ''}

SUBJECTS (${subjects.length} logged):
${jsonEncode(subjectData)}

ACHIEVEMENTS (${achievements.length} logged):
${jsonEncode(achievementData)}

LEADERSHIP & ACTIVITIES (${leadership.length} logged):
${jsonEncode(leadershipData)}

COMPETITIONS (${competitions.length} logged):
${jsonEncode(competitionData)}

LETTERS OF RECOMMENDATION:
- Total requested: ${lorTokens.length}
- Approved: ${lorTokens.where((l) => l.isApproved).length}
- Pending:  ${lorTokens.where((l) => !l.isApproved && !l.isGenerating).length}
${lorData.isEmpty ? '(none requested yet)' : jsonEncode(lorData)}

Analyse this student's complete profile against what a competitive applicant to the stated target typically presents. Return ONLY the JSON object — no markdown, no explanation.
''';
  }

  // ─── System prompt ────────────────────────────────────────────────────────

  static const _kSystemPrompt = '''
You are an elite university admissions auditor with 20 years of experience evaluating applications to top-tier universities worldwide — including Oxbridge, the Ivy League, top US liberal arts colleges, and leading universities in Asia, Australia, and the Middle East. You understand precisely what separates competitive from uncompetitive applicants at each institution and program.

Your task: analyse the student profile provided against their stated target university and program. Be rigorous, specific, and honest. Reference actual data from the profile (real competition names, subject scores, achievement levels) in your analysis.

You MUST respond with ONLY a valid JSON object — no markdown fences, no preamble, no explanation, no trailing text. The JSON must follow this exact structure:

{
  "universityName": "full university name as you know it",
  "programName": "full program / course name",
  "overallStatus": "STRONG" or "CAUTION" or "CRITICAL",
  "checklist": [
    {
      "category": "Academic Profile",
      "status": "VERIFIED" or "WARNING" or "CRITICAL",
      "title": "concise check title (max 8 words)",
      "detail": "2-3 sentences of specific analysis referencing the student's actual logged data",
      "actionPrompt": "specific 1-2 sentence action the student should take right now"
    }
  ],
  "narrativeCoherencyScore": integer 0 to 100,
  "narrativeGap": "1-2 sentence description of the mismatch between stated interests and logged evidence, or null if narrative is coherent",
  "topPriorityAction": "single highest-impact action written as a direct command"
}

Category rules — include at least one item per category:
- "Academic Profile": grades, predicted scores, subject choices
- "Competition Portfolio": breadth, level, relevance to program
- "Letters of Recommendation": count, status, strength
- "Narrative Coherency": alignment between interests, activities, and stated program
- "Profile Completeness": gaps in the profile data itself
- "Application Timeline": deadline urgency, missing components

Status rules:
- STRONG = genuinely competitive; profile meets or exceeds typical admitted student
- CAUTION = meaningful strengths but notable gaps that must be addressed before submission
- CRITICAL = significant weaknesses that make acceptance unlikely without major changes

overallStatus rules:
- STRONG = most checklist items VERIFIED, no CRITICAL items
- CAUTION = mix of VERIFIED and WARNING items, at most one CRITICAL
- CRITICAL = two or more CRITICAL checklist items

Calibration:
- Do not be falsely encouraging. If the profile is sparse or weak for this specific institution, say so clearly.
- If fewer than 2 subjects, 0 achievements, 0 competitions, or 0 LORs are logged, mark Profile Completeness as CRITICAL.
- narrativeCoherencyScore: 0-30 poor, 31-60 moderate, 61-80 good, 81-100 excellent
- topPriorityAction must be the single change with the highest admission impact, written as a direct command (start with a verb).
- Generate 6-9 checklist items total.
''';
}
