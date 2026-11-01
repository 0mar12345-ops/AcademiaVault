import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Thin wrapper around SharedPreferences that serialises domain objects to JSON.
/// Constructed once at startup and injected via Riverpod override.
class StorageService {
  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // ─── Chat Messages ───────────────────────────────────────────────────────

  static const _chatKey = 'chat_messages_v1';

  List<ChatMessage> loadChatMessages() {
    final raw = _prefs.getString(_chatKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((j) => ChatMessage.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[StorageService] Failed to parse chat messages: $e');
      return [];
    }
  }

  Future<void> saveChatMessages(List<ChatMessage> messages) async {
    try {
      await _prefs.setString(
        _chatKey,
        jsonEncode(messages.map((m) => m.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('[StorageService] Failed to save chat messages: $e');
    }
  }

  // ─── Registered Competitions ─────────────────────────────────────────────

  static const _regKey = 'registered_competitions_v1';

  Set<String> loadRegisteredCompetitions() {
    return (_prefs.getStringList(_regKey) ?? []).toSet();
  }

  Future<void> saveRegisteredCompetitions(Set<String> names) async {
    await _prefs.setStringList(_regKey, names.toList());
  }

  // ─── User Profile ────────────────────────────────────────────────────────

  static const _profileKey = 'user_profile_v1';

  UserProfile? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  // ─── Cookie Consent ──────────────────────────────────────────────────────

  static const _cookieConsentKey = 'cookie_consent_v1';

  CookieConsent? loadCookieConsent() {
    final raw = _prefs.getString(_cookieConsentKey);
    if (raw == null) return null;
    try {
      return CookieConsent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCookieConsent(CookieConsent consent) async {
    await _prefs.setString(_cookieConsentKey, jsonEncode(consent.toJson()));
  }

  // ─── Theme Mode ──────────────────────────────────────────────────────────
  // Stored locally so the correct theme applies instantly on next launch,
  // before the Firestore profile has loaded — same local-first pattern as
  // cookie consent above.

  static const _themeModeKey = 'theme_mode_v1';

  String? loadThemeMode() => _prefs.getString(_themeModeKey);

  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString(_themeModeKey, mode);
  }

  // ─── Mascot Greeting ─────────────────────────────────────────────────────
  // The landing page's first-load greeting re-shows after a 7-day gap rather
  // than only once ever, so a lapsed visitor gets re-introduced without
  // repeat visitors seeing it on every single page load.

  static const _mascotGreetingKey = 'mascot_greeting_last_shown_v1';

  bool shouldShowMascotGreeting() {
    final ms = _prefs.getInt(_mascotGreetingKey);
    if (ms == null) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateTime.now().difference(last) > const Duration(days: 7);
  }

  Future<void> markMascotGreetingShown() async {
    await _prefs.setInt(
      _mascotGreetingKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ─── Convenience ─────────────────────────────────────────────────────────

  Future<void> clearAll() async => _prefs.clear();
}
