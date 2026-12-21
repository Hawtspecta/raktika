import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/consent_repository.dart';

final consentRepositoryProvider = Provider<ConsentRepository>((ref) {
  return ConsentRepository(firestore: ref.watch(firestoreProvider));
});

class ConsentController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> acceptConsent() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      state = AsyncError('Please sign in again to continue.', StackTrace.current);
      return false;
    }

    state = const AsyncLoading();
    try {
      final profile = ref.read(userProfileStreamProvider).asData?.value;
      final displayName = (profile?.displayName.isNotEmpty ?? false)
          ? profile!.displayName
          : (user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : (user.email?.split('@').first ?? 'Avvare user');

      await ref.read(consentRepositoryProvider).acceptConsent(
            uid: user.uid,
            email: user.email ?? '',
            displayName: displayName,
          );
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(
        'Could not save your consent right now. Please try again.',
        st,
      );
      return false;
    }
  }
}

final consentControllerProvider =
    NotifierProvider<ConsentController, AsyncValue<void>>(
  ConsentController.new,
);
