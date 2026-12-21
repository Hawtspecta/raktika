import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router_guard.dart';
import '../data/auth_repository.dart';
import '../data/user_profile.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

/// Emits the currently signed-in Firebase user (or null).
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Emits the current user's Firestore profile document (or null).
final userProfileStreamProvider = StreamProvider<AvvareUserProfile?>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);
  final user = authAsync.asData?.value;
  if (user == null) {
    return Stream.value(null);
  }
  return ref.watch(authRepositoryProvider).watchUserProfile(user.uid);
});

/// Computes the AuthGateState watched by GoRouter for redirects.
final authGateStateProvider = Provider<AuthGateState>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);

  if (authAsync.isLoading) {
    return const AuthGateState(
      isLoading: true,
      isSignedIn: false,
      hasConsent: false,
    );
  }

  final user = authAsync.asData?.value;
  if (user == null) {
    return const AuthGateState(
      isLoading: false,
      isSignedIn: false,
      hasConsent: false,
    );
  }

  final profileAsync = ref.watch(userProfileStreamProvider);
  if (profileAsync.isLoading) {
    return const AuthGateState(
      isLoading: true,
      isSignedIn: true,
      hasConsent: false,
    );
  }

  final profile = profileAsync.asData?.value;
  return AuthGateState(
    isLoading: false,
    isSignedIn: true,
    hasConsent: profile?.hasAcceptedConsent ?? false,
  );
});

/// Handles async auth actions (loading + readable error state).
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(readableAuthError(e), st);
      return false;
    }
  }

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(authRepositoryProvider)
          .signUpWithEmail(name: name, email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(readableAuthError(e), st);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    try {
      final signedIn =
          await ref.read(authRepositoryProvider).signInWithGoogle();
      state = const AsyncData(null);
      return signedIn;
    } catch (e, st) {
      state = AsyncError(readableAuthError(e), st);
      return false;
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      return null;
    } catch (e) {
      return readableAuthError(e);
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await ref.read(authRepositoryProvider).signOut();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(readableAuthError(e), st);
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
