import 'package:firebase_auth/firebase_auth.dart';
import 'package:teinte/core/errors/app_exception.dart';

/// Firebase Auth SDK wrapper.
///
/// Only handles authentication operations (sign-up, sign-in, sign-out, etc.).
/// Database profile CRUD lives in [UserRepository].
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign up with email and password. Returns the Firebase [User].
  Future<User> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          message: 'Sign up failed. Please try again.',
        );
      }
      if (displayName != null && displayName.isNotEmpty) {
        await user.updateDisplayName(displayName);
      }
      if (_auth.currentUser == null) {
        throw const AuthException(
          message: 'Check your email to confirm your account before signing in.',
        );
      }
      return _auth.currentUser!;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: _mapAuthError(e),
        originalError: e,
      );
    }
  }

  /// Sign in with email and password. Returns the Firebase [User].
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          message: 'Sign in failed. Please try again.',
        );
      }
      return user;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: _mapAuthError(e),
        originalError: e,
      );
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Send password reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw AuthException(
        message: _mapAuthError(e),
        originalError: e,
      );
    }
  }

  /// Delete the current user account.
  ///
  /// May throw with code `requires-recent-login` if the user needs to
  /// re-authenticate first.
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'No signed-in user to delete.');
      }
      await user.delete();
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: _mapAuthError(e),
        originalError: e,
      );
    }
  }

  String _mapAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Invalid email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password is too weak. Use at least 8 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'requires-recent-login':
          return 'Please sign in again before deleting your account.';
        case 'operation-not-allowed':
          return 'Email/password sign-in is not enabled.';
        case 'network-request-failed':
          return 'Network error. Check your connection and try again.';
        case 'invalid-action-code':
        case 'expired-action-code':
          return 'This password reset link is invalid or has expired. '
              'Please request a new one.';
        default:
          return 'Authentication failed: ${error.message ?? error.code}';
      }
    }
    return 'Authentication failed: $error';
  }
}
