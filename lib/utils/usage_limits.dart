// Pure logic for the free vs paid usage limits (AI Coach, stage 1).
// Kept Firestore-free and BuildContext-free so it is directly unit testable.

/// Features that currently participate in usage limiting. Mirrors the
/// allow list enforced in firestore.rules (isAllowedUsageFeature); a feature
/// not in this list must never be passed to [usageDocId] or
/// [resolveFeatureLimit].
const List<String> kUsageLimitedFeatures = [
  'aiCoach',
  'shield',
  'intelligenceReport',
  'lor',
  'stepHelp',
];

/// Fallback limits used when config/limits is missing, unreachable, or does
/// not yet have a field for a given feature. Must match the field naming
/// convention used in firestore.rules (featureLimit()) and in the
/// config/limits document itself ("${feature}FreeMonthly"), and must stay in
/// sync with the per-feature fallback values hardcoded into featureLimit()
/// in firestore.rules.
const Map<String, int> kDefaultFreeLimits = {
  'aiCoach': 5,
  'shield': 1,
  'intelligenceReport': 1,
  'lor': 2,
  'stepHelp': 10,
};

/// Builds the zero-padded "yyyyMM" month key for [date], for example
/// "202612" for December 2026. Used as the second half of a usage document
/// id, and must match the month key firestore.rules computes from
/// request.time for the same calendar month.
///
/// [date] must already be in UTC (`date.isUtc`), since request.time in
/// firestore.rules is always UTC. Every caller must pass
/// `DateTime.now().toUtc()`, never `DateTime.now()`, or a session right
/// around midnight local time could be filed under the wrong month on a
/// device set to a non-UTC timezone.
String usageMonthKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  return '${date.year}$month';
}

/// Builds the usage document id for [feature] in the month containing
/// [date], for example "aiCoach_202612". [date] must already be in UTC,
/// see [usageMonthKey].
String usageDocId(String feature, DateTime date) =>
    '${feature}_${usageMonthKey(date)}';

/// Resolves the free monthly limit for [feature] from the config/limits
/// document data, falling back to [kDefaultFreeLimits] when the document is
/// missing, could not be read, or does not have a field for this feature.
int resolveFeatureLimit(String feature, Map<String, dynamic>? configLimits) {
  final key = '${feature}FreeMonthly';
  final value = configLimits?[key];
  if (value is int) return value;
  return kDefaultFreeLimits[feature] ?? 0;
}

/// How many sessions remain this month given a [limit] and how many have
/// already been [used]. Never negative.
int remainingSessions({required int limit, required int used}) {
  final remaining = limit - used;
  return remaining < 0 ? 0 : remaining;
}

/// Thrown by a screen-level "check remaining before calling" pre-check
/// (not by Firestore itself) when a soft usage limit has already been
/// reached, so a caller several layers away from Firestore/Riverpod (for
/// example a widget that only talks through a plain callback, with no
/// FirestoreService dependency of its own) can still tell "you're out of
/// free uses this month" apart from a generic/network failure, without
/// importing FirestoreService just for that distinction.
class FeatureLimitReachedException implements Exception {
  @override
  String toString() => 'FeatureLimitReachedException';
}
