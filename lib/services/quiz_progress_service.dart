import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether a user has completed each [Quiz], purely on-device via
/// SharedPreferences — mirrors [LessonProgressService], since quiz
/// completion is used the same way: a one-time gate on awarding XP.
abstract final class QuizProgressService {
  static String _doneKey(String quizId) => 'quiz_completed_$quizId';

  static Future<bool> isCompleted(String quizId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_doneKey(quizId)) ?? false;
  }

  static Future<void> markCompleted(String quizId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey(quizId), true);
  }
}
