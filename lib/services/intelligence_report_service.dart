import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:intl/intl.dart';
import '../core/ai_models.dart';
import '../models/models.dart';

/// Calls Gemini 2.5 Flash to produce a structured university-competitiveness
/// report for the current user's vault data.
///
/// Uses the same FirebaseAI.googleAI() pattern as AiCoachService, so no
/// client-side API key is needed — Firebase App Check secures the endpoint.
class IntelligenceReportService {
  IntelligenceReportService._();
  static final IntelligenceReportService instance =
      IntelligenceReportService._();

  late final GenerativeModel _model =
      FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance).generativeModel(
        model: kGeminiModel,
        systemInstruction: Content.system(_systemPrompt),
      );

  // ─── Public API ───────────────────────────────────────────────────────────

  /// Streams raw text chunks from Gemini as they arrive.
  Stream<String> streamReport({
    required String name,
    required String yearLevel,
    required List<String> interests,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) async* {
    final prompt = _buildPrompt(
      name: name,
      yearLevel: yearLevel,
      interests: interests,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
    );
    final stream = _model.generateContentStream([Content.text(prompt)]);
    await for (final response in stream) {
      final text = response.text;
      if (text != null && text.isNotEmpty) yield text;
    }
  }

  // ─── Parser ───────────────────────────────────────────────────────────────

  static IntelligenceReport? parse(String raw, DateTime generatedAt) {
    try {
      int parseScore(String pattern) {
        final m = RegExp('$pattern:\\s*(\\d+)').firstMatch(raw);
        return int.tryParse(m?.group(1) ?? '0') ?? 0;
      }

      String parseField(String key) {
        final m = RegExp('$key:\\s*(.+)', multiLine: true).firstMatch(raw);
        return m?.group(1)?.trim() ?? '';
      }

      // Multi-line block between two markers
      String parseBlock(String startKey, String endPattern) {
        final startMarker = '$startKey:\n';
        final start = raw.indexOf(startMarker);
        if (start == -1) return '';
        final contentStart = start + startMarker.length;
        final endMatch = RegExp(
          endPattern,
          multiLine: true,
        ).firstMatch(raw.substring(contentStart));
        return endMatch != null
            ? raw.substring(contentStart, contentStart + endMatch.start).trim()
            : raw.substring(contentStart).trim();
      }

      final strengths = parseBlock('STRENGTHS', r'^GAPS:');
      final gaps = parseBlock('GAPS', r'^ACTION 1 TITLE:');

      final actions = <IntelligenceAction>[];
      for (var i = 1; i <= 3; i++) {
        final title = parseField('ACTION $i TITLE');
        final body = parseField('ACTION $i BODY');
        if (title.isNotEmpty)
          actions.add(IntelligenceAction(title: title, body: body));
      }

      return IntelligenceReport(
        overallScore: parseScore('SCORE'),
        calibration: parseField('CALIBRATION'),
        academicScore: parseScore('ACADEMIC'),
        competitionScore: parseScore('COMPETITION'),
        leadershipScore: parseScore('LEADERSHIP'),
        uniquenessScore: parseScore('UNIQUENESS'),
        strengths: strengths,
        gaps: gaps,
        actions: actions,
        generatedAt: generatedAt,
        rawText: raw,
      );
    } catch (_) {
      return null;
    }
  }

  // ─── Prompt builder ───────────────────────────────────────────────────────

  static String _buildPrompt({
    required String name,
    required String yearLevel,
    required List<String> interests,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
  }) {
    final fmt = DateFormat('d MMM yyyy');
    final buf = StringBuffer();

    buf.writeln('STUDENT PROFILE TO ANALYSE:');
    buf.writeln('Name: $name');
    buf.writeln('Year Level: $yearLevel');
    buf.writeln(
      'Declared Interests: ${interests.isEmpty ? "None" : interests.join(", ")}',
    );

    buf.writeln('\nACADEMIC SUBJECTS (${subjects.length} total):');
    if (subjects.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final s in subjects) {
        final pct = (s.percentage * 100).toStringAsFixed(0);
        buf.writeln(
          '• ${s.name} (${s.code}): ${s.score.toStringAsFixed(0)}/${s.maxScore.toStringAsFixed(0)} ($pct%)',
        );
      }
    }

    buf.writeln('\nACHIEVEMENTS & AWARDS (${achievements.length} total):');
    if (achievements.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final a in achievements) {
        buf.writeln(
          '• [${a.level}] ${a.title} — ${a.organization}: ${a.description}',
        );
      }
    }

    buf.writeln('\nLEADERSHIP & ACTIVITIES (${leadership.length} total):');
    if (leadership.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final r in leadership) {
        buf.writeln(
          '• ${r.role} at ${r.organization} (${r.period}, ~${r.memberCount} members)',
        );
      }
    }

    buf.writeln(
      '\nSAVED / TRACKED COMPETITIONS (${competitions.length} total):',
    );
    if (competitions.isEmpty) {
      buf.writeln('None saved.');
    } else {
      for (final c in competitions) {
        final status = c.isPast ? 'past' : '${c.daysUntil}d remaining';
        buf.writeln('• ${c.name} (${fmt.format(c.deadline)}, $status)');
      }
    }

    return buf.toString();
  }

  // ─── System prompt ────────────────────────────────────────────────────────

  static const _systemPrompt = r'''
You are an elite university admissions strategist with 20+ years of experience advising applicants to Oxford, Harvard, MIT, and equivalently selective institutions. Your role is to give students a ruthlessly honest, calibrated assessment of their academic competition profile from the perspective of a senior admissions officer.

CRITICAL — OUTPUT FORMAT:
Produce your response in EXACTLY the following format. Every field is required. No markdown, no additional headers, no deviation from this structure:

SCORE: [integer 0-100]/100
CALIBRATION: [one sentence, e.g. "68/100 — competitive for Top 100 globally, strong regional profile, not yet differentiated for Top 20"]

ACADEMIC: [integer 0-25]/25
COMPETITION: [integer 0-25]/25
LEADERSHIP: [integer 0-25]/25
UNIQUENESS: [integer 0-25]/25

STRENGTHS:
[One paragraph, 3–5 sentences. Name specific items from the profile data. Do not be vague or generic — if the student has a specific achievement or score, reference it.]

GAPS:
[One paragraph, 3–5 sentences. Identify the critical gaps a top-20 admissions officer would notice. Be direct and specific about what is missing, underdeveloped, or disqualifying at the highest level.]

ACTION 1 TITLE: [Name of a specific competition, activity, or achievement type — 3–8 words]
ACTION 1 BODY: [One sentence explaining why this specific action has the highest strategic impact for this student's particular profile and gap set.]

ACTION 2 TITLE: [Name of a specific competition, activity, or achievement type — 3–8 words]
ACTION 2 BODY: [One sentence explaining why this specific action has the highest strategic impact for this student's particular profile and gap set.]

ACTION 3 TITLE: [Name of a specific competition, activity, or achievement type — 3–8 words]
ACTION 3 BODY: [One sentence explaining why this specific action has the highest strategic impact for this student's particular profile and gap set.]

SCORING CALIBRATION — apply this scale rigorously:
• 90–100: International olympiad medal level. Genuine contender for Oxbridge/MIT/Ivy.
• 75–89: Strong. Competitive for top-50 globally. Needs differentiation for top-10.
• 60–74: Competitive for top-100 globally. Lacks depth or uniqueness required for top-20.
• 45–59: Potential but significant gaps. Good universities; not elite without major improvement.
• 0–44: Early-stage profile. Needs substantial development across most dimensions.

DIMENSION SCORING:
• Academic Strength (0–25): Grades/scores, subject breadth, curriculum rigour.
• Competition Portfolio (0–25): Competitions entered, results achieved, prestige tier.
• Leadership & Impact (0–25): Leadership roles, scale of influence, uniqueness of contribution.
• Profile Uniqueness (0–25): Coherent narrative, distinctive angle, memorability among 50,000 applicants.

Be direct. Do not flatter. A student with a mediocre profile should receive a mediocre score — honest calibration is more valuable to them than false encouragement. Your role is strategic advisor, not cheerleader.
''';
}
