import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:intl/intl.dart';
import '../core/ai_models.dart';
import '../models/models.dart';

/// Generates a Context Briefing Pack and full LOR draft using Gemini 2.5 Flash.
/// Uses the same FirebaseAI.googleAI() pattern as AiCoachService.
class LorService {
  LorService._();
  static final LorService instance = LorService._();

  late final GenerativeModel _model =
      FirebaseAI.googleAI(appCheck: FirebaseAppCheck.instance).generativeModel(
        model: kGeminiModel,
        systemInstruction: Content.system(_systemPrompt),
      );

  // ─── Public API ───────────────────────────────────────────────────────────

  Stream<String> streamLor({
    required String studentName,
    required String yearLevel,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required String teacherContext,
    required String highlights,
  }) async* {
    final prompt = _buildPrompt(
      studentName: studentName,
      yearLevel: yearLevel,
      subjects: subjects,
      achievements: achievements,
      leadership: leadership,
      competitions: competitions,
      teacherContext: teacherContext,
      highlights: highlights,
    );
    final stream = _model.generateContentStream([Content.text(prompt)]);
    await for (final response in stream) {
      final text = response.text;
      if (text != null && text.isNotEmpty) yield text;
    }
  }

  // ─── Parser ───────────────────────────────────────────────────────────────

  /// Returns (briefingPack, lorDraft) or null if parsing fails.
  static (String, String)? parse(String raw) {
    const briefingKey = 'BRIEFING PACK:';
    const lorKey = 'LOR DRAFT:';
    final bp = raw.indexOf(briefingKey);
    final ld = raw.indexOf(lorKey);
    if (bp == -1 || ld == -1 || ld <= bp) return null;
    final briefing = raw.substring(bp + briefingKey.length, ld).trim();
    final draft = raw.substring(ld + lorKey.length).trim();
    return (briefing, draft);
  }

  // ─── Prompt builder ───────────────────────────────────────────────────────

  static String _buildPrompt({
    required String studentName,
    required String yearLevel,
    required List<Subject> subjects,
    required List<Achievement> achievements,
    required List<LeadershipRole> leadership,
    required List<MyCompetition> competitions,
    required String teacherContext,
    required String highlights,
  }) {
    final fmt = DateFormat('d MMM yyyy');
    final buf = StringBuffer();

    buf.writeln('STUDENT PROFILE:');
    buf.writeln('Name: $studentName');
    buf.writeln('Year Level: $yearLevel');
    buf.writeln('Teacher Context: $teacherContext');
    buf.writeln(
      'Student-Highlighted Achievements: ${highlights.isEmpty ? "None provided" : highlights}',
    );

    buf.writeln('\nACADEMIC SUBJECTS:');
    if (subjects.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final s in subjects) {
        buf.writeln(
          '• ${s.name} (${s.code}): ${s.score.toStringAsFixed(0)}/${s.maxScore.toStringAsFixed(0)} — ${s.grade}',
        );
      }
    }

    buf.writeln('\nACHIEVEMENTS & AWARDS:');
    if (achievements.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final a in achievements) {
        buf.writeln(
          '• [${a.level}] ${a.title} — ${a.organization}: ${a.description} (${fmt.format(a.date)})',
        );
      }
    }

    buf.writeln('\nLEADERSHIP & ACTIVITIES:');
    if (leadership.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final r in leadership) {
        buf.writeln('• ${r.role} at ${r.organization} (${r.period})');
      }
    }

    buf.writeln('\nSAVED COMPETITIONS:');
    if (competitions.isEmpty) {
      buf.writeln('None recorded.');
    } else {
      for (final c in competitions) {
        buf.writeln(
          '• ${c.name} (${c.isPast ? "completed" : "${c.daysUntil}d remaining"})',
        );
      }
    }

    return buf.toString();
  }

  // ─── System prompt ────────────────────────────────────────────────────────

  static const _systemPrompt = r'''
You are an expert letter of recommendation writer with experience supporting applicants to Oxford, Harvard, MIT, and the world's most selective universities. You write in the voice of a recommending teacher or mentor — not the student.

TASK: Produce two documents based on the student profile you receive.

OUTPUT FORMAT — follow exactly, no markdown, no deviation:

BRIEFING PACK:
[A 200-word briefing for the teacher summarising what this student has achieved that is directly relevant to the teacher's stated context. Write as a structured briefing: what did the student do, how well did they do it, and what should the teacher emphasise. Reference specific data — grades, competition names, roles — not vague generalities. This prepares the teacher to verify and personalise the LOR.]

LOR DRAFT:
Dear Admissions Committee,
[A 400-word personalised letter of recommendation. Write in first-person teacher voice. Weave in specific achievements, competition results, leadership roles, and grades from the student's profile. Do not use generic superlatives ('exceptional student', 'great potential') without anchoring them to specific evidence. Show the student's character and trajectory, not just a list of accomplishments. End with an unequivocal recommendation.]

RULES:
— Use ONLY facts from the profile. No fabrications.
— Reference specific item names (competition names, subject codes, role titles).
— The tone is warm, precise, and credible — a mentor who has watched this student grow.
— Tailor the letter to the teacher's stated context (subject or club).
''';
}
