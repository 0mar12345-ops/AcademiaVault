// Pure validation for the user-chosen leaderboard display name feature.
// Kept dependency-free (no Firestore, no BuildContext) so it is easy to
// unit test and reuse from both the Settings UI and any future caller.

const Set<String> kReservedLeaderboardNames = {
  // Roles that could be mistaken for AcademiaVault staff or moderation.
  'admin',
  'administrator',
  'support',
  'academiavault',
  'moderator',
  'mod',
  'staff',
  'official',
  // Short profanity list.
  'fuck',
  'shit',
  'bitch',
  'asshole',
  'cunt',
  'nigger',
  'nigga',
  'fag',
  'faggot',
  'slut',
  'whore',
  'rape',
  'rapist',
  'nazi',
  'hitler',
};

final RegExp _leaderboardNamePattern = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');

/// Validates a candidate leaderboard display name.
///
/// Returns null when [name] is valid. Otherwise returns a short,
/// user-facing error message explaining why it was rejected.
String? validateLeaderboardName(String name) {
  if (name.length < 3 || name.length > 16) {
    return 'Display name must be 3 to 16 characters.';
  }
  if (!_leaderboardNamePattern.hasMatch(name)) {
    return 'Use only letters, digits and underscore, starting with a letter.';
  }
  if (kReservedLeaderboardNames.contains(name.toLowerCase())) {
    return 'That name is not available. Please choose another.';
  }
  return null;
}
