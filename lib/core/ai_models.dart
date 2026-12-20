/// Shared Gemini model name for every Firebase AI Logic call in the app.
///
/// gemini-2.5-flash is deprecated: Firebase routes it to gemini-3.5-flash-lite
/// automatically since December 1, 2026. This constant names that replacement
/// explicitly instead of relying on the auto-route, per Firebase's own
/// guidance to use an explicit model name in production.
const String kGeminiModel = 'gemini-3.5-flash-lite';

/// Default model for the AI Coach specifically. Kept separate from
/// [kGeminiModel] so the coach can be switched (by hand, via config/limits'
/// optional `coachModel` field) without touching the other five services.
const String kCoachModelDefault = 'gemini-3.5-flash-lite';

/// Models the coach is allowed to use when `config/limits.coachModel`
/// names one. Keeps a value typed into the Firebase console from pointing
/// the coach at an arbitrary, unvetted model string.
const Set<String> kCoachModelAllowList = {
  'gemini-3.5-flash-lite',
  'gemini-3.8-flash',
};

/// Resolves the coach's model name from the optional `coachModel` field of
/// `config/limits`, falling back to [kCoachModelDefault] when it is absent,
/// not a string, or not on [kCoachModelAllowList].
String resolveCoachModel(Map<String, dynamic>? configLimits) {
  final value = configLimits?['coachModel'];
  if (value is String && kCoachModelAllowList.contains(value)) {
    return value;
  }
  return kCoachModelDefault;
}
