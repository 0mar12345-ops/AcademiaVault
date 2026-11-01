import 'package:shared_preferences/shared_preferences.dart';

/// Tracks how far a user has gotten through each [Lesson], purely on-device
/// via SharedPreferences — lesson progress is lightweight practice content,
/// not synced profile data like the rest of the app.
abstract final class LessonProgressService {
  static String _stepKey(String lessonId) => 'lesson_progress_$lessonId';
  static String _doneKey(String lessonId) => 'lesson_completed_$lessonId';

  static Future<int> stepsCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_stepKey(lessonId)) ?? 0;
  }

  static Future<void> saveStepsCompleted(String lessonId, int steps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_stepKey(lessonId), steps);
  }

  static Future<bool> isCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_doneKey(lessonId)) ?? false;
  }

  static Future<void> markCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey(lessonId), true);
  }

  static String _reflectionKey(String lessonId, int stepIndex) =>
      'lesson_reflection_${lessonId}_$stepIndex';

  static Future<String> loadReflection(String lessonId, int stepIndex) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_reflectionKey(lessonId, stepIndex)) ?? '';
  }

  static Future<void> saveReflection(
    String lessonId,
    int stepIndex,
    String text,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reflectionKey(lessonId, stepIndex), text);
  }
}
