/// Shared Gemini model name for every Firebase AI Logic call in the app.
///
/// gemini-2.5-flash is deprecated: Firebase routes it to gemini-3.5-flash-lite
/// automatically since December 1, 2026. This constant names that replacement
/// explicitly instead of relying on the auto-route, per Firebase's own
/// guidance to use an explicit model name in production.
const String kGeminiModel = 'gemini-3.5-flash-lite';
