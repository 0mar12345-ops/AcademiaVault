import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around FirebaseAuth. All Firebase-specific types are
/// contained here so the rest of the app only imports this service.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── Streams & current state ──────────────────────────────────────────────

  /// Emits the current [User] whenever sign-in state changes, or null on
  /// sign-out. Backed by Firebase's persistent local cache.
  Stream<User?> get authStateChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => _auth.currentUser != null;

  // ─── Operations ───────────────────────────────────────────────────────────

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> createAccount(String email, String password) => _auth
      .createUserWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();

  /// Opens a Google OAuth pop-up (web only).
  /// On success, Firebase automatically links or creates the user account.
  Future<UserCredential> signInWithGoogle() =>
      _auth.signInWithPopup(GoogleAuthProvider());

  // ─── Error messages ───────────────────────────────────────────────────────

  /// Returns true for pop-up cancellations that should be handled silently
  /// (user closed the window themselves — not an error worth surfacing).
  static bool isSilentError(FirebaseAuthException e) =>
      e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request';

  /// Converts a [FirebaseAuthException] into a short, user-facing string.
  static String friendlyError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' => 'No account found for that email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' => 'Incorrect email or password.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' => 'Password must be at least 6 characters.',
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' => 'Network error. Check your connection.',
      'operation-not-allowed' =>
        'This sign-in method is not enabled for this project.',
      'popup-blocked' =>
        'Pop-up was blocked. Allow pop-ups for this site and try again.',
      _ => 'Something went wrong (${e.code}). Please try again.',
    };
  }
}
