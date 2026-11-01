import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';

/// Prefers the Firestore-backed [profile] name (written synchronously during
/// onboarding) over the Firebase Auth [user]'s displayName, which can lag
/// behind until the next authStateChanges() emission. Falls back to the
/// email prefix, then a generic label, so callers never render a raw email
/// as if it were the user's name.
String resolveDisplayName({
  required UserProfile? profile,
  required User? user,
}) {
  if (profile != null && profile.name.isNotEmpty) return profile.name;
  if (user?.displayName?.isNotEmpty == true) return user!.displayName!;
  if (user?.email?.isNotEmpty == true) return user!.email!.split('@').first;
  return 'Student';
}

String initialsFor(String displayName) {
  final initials = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
  return initials.isEmpty ? '?' : initials;
}
