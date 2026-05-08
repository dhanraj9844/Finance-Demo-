import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/datasources/auth_datasource.dart';
import '../../../domain/models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../services/fcm_service.dart'; // ← ADD THIS IMPORT

enum AuthStatus { initial, loading, success, error }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({this.status = AuthStatus.initial, this.errorMessage});

  AuthState copyWithLoading() => const AuthState(status: AuthStatus.loading);

  AuthState copyWithError(String msg) =>
      AuthState(status: AuthStatus.error, errorMessage: msg);

  AuthState copyWithSuccess() => const AuthState(status: AuthStatus.success);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthDatasource _auth;

  AuthNotifier(this._auth) : super(const AuthState());

  // ── LOGIN ──────────────────────────────────────────
  Future<void> login({required String email, required String password}) async {
    state = state.copyWithLoading();

    try {
      // Step 1 — Sign in with Firebase Auth
      await _auth.login(email: email, password: password);

      // Step 2 — Initialize FCM AFTER successful login
      // ↓↓↓ THIS IS WHERE YOU ADD IT ↓↓↓
      await fcmService.initialize();
      // ↑↑↑ ADD IT RIGHT HERE ↑↑↑

      state = state.copyWithSuccess();
    } on FirebaseAuthException catch (e) {
      state = state.copyWithError(_getErrorMessage(e.code));
    } catch (e) {
      state = state.copyWithError('Something went wrong. Try again.');
    }
  }

  // ── REGISTER ───────────────────────────────────────
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWithLoading();

    try {
      // Step 1 — Create user in Firebase Auth
      final credential = await _auth.register(email: email, password: password);

      final uid = credential.user!.uid;

      // Step 2 — Create user document in Firestore
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .set(
            UserModel(
              uid: uid,
              name: name,
              email: email,
              currency: AppConstants.defaultCurrency,
              createdAt: DateTime.now(),
            ).toMap(),
          );

      // Step 3 — Initialize FCM AFTER creating Firestore doc
      // ↓↓↓ THIS IS WHERE YOU ADD IT ↓↓↓
      await fcmService.initialize();
      // ↑↑↑ ADD IT RIGHT HERE ↑↑↑

      state = state.copyWithSuccess();
    } on FirebaseAuthException catch (e) {
      state = state.copyWithError(_getErrorMessage(e.code));
    } catch (e) {
      state = state.copyWithError('Something went wrong. Try again.');
    }
  }

  // ── LOGOUT ─────────────────────────────────────────
  Future<void> logout() async {
    await _auth.logout();
    state = const AuthState();
  }

  // Convert Firebase error codes → readable messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  return AuthNotifier(ref.read(authDatasourceProvider));
});
