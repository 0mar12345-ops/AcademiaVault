import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

/// Singleton access to the AuthService.
final authServiceProvider = Provider<AuthService>((_) => AuthService.instance);

/// Stream of the current Firebase [User]. Emits null when signed out.
/// Use this to gate routing and UI.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
