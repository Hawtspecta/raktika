import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/user_profile.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(
    firestore: ref.watch(firestoreProvider),
    firebaseAuth: ref.watch(firebaseAuthProvider),
  );
});

enum DeleteAccountOutcome { deleted, requiresRecentLogin, failed }

class ProfileController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> deleteMyData() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return false;

    state = const AsyncLoading();
    try {
      await ref.read(profileRepositoryProvider).deleteUserData(user.uid);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(
        'Could not delete your data right now. Please try again.',
        st,
      );
      return false;
    }
  }

  Future<DeleteAccountOutcome> deleteAccount() async {
    state = const AsyncLoading();
    try {
      await ref.read(profileRepositoryProvider).deleteAccount();
      state = const AsyncData(null);
      return DeleteAccountOutcome.deleted;
    } on FirebaseAuthException catch (e, st) {
      if (e.code == 'requires-recent-login') {
        state = AsyncError(readableAuthError(e), st);
        return DeleteAccountOutcome.requiresRecentLogin;
      }
      state = AsyncError(readableAuthError(e), st);
      return DeleteAccountOutcome.failed;
    } catch (e, st) {
      state = AsyncError(readableAuthError(e), st);
      return DeleteAccountOutcome.failed;
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, AsyncValue<void>>(
  ProfileController.new,
);
