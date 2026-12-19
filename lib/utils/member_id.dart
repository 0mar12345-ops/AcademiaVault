import 'dart:math';

// Excludes 0, O, 1, I so a member ID read aloud or typed back in is never
// ambiguous.
const String _kMemberIdAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

final RegExp _memberIdPattern = RegExp(r'^AV-[A-HJ-NP-Z2-9]{6}$');

/// Generates a new candidate member ID, "AV-" followed by 6 characters from
/// [_kMemberIdAlphabet], drawn from a cryptographically secure random source.
/// Callers are responsible for checking the result is not already claimed.
String generateMemberId() {
  final random = Random.secure();
  final buffer = StringBuffer('AV-');
  for (var i = 0; i < 6; i++) {
    buffer.write(_kMemberIdAlphabet[random.nextInt(_kMemberIdAlphabet.length)]);
  }
  return buffer.toString();
}

/// Whether [id] matches the member ID format exactly: "AV-" plus 6
/// characters from the restricted alphabet.
bool isValidMemberId(String id) => _memberIdPattern.hasMatch(id);
