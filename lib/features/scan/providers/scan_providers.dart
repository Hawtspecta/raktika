import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../../results/models/test_result.dart';
import '../../results/providers/results_providers.dart';
import '../data/strip_scanner_service.dart';

final stripScannerServiceProvider = Provider<StripScannerService>((ref) {
  return StripScannerService();
});

/// Handles simulated processing and persisting the simulated result to Firestore.
class ScanController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<TestResult?> runSimulatedScan() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      state = AsyncError('Please sign in again to continue.', StackTrace.current);
      return null;
    }

    state = const AsyncLoading();
    try {
      final sampleState =
          await ref.read(stripScannerServiceProvider).simulateAnalysis();
      final saved = await ref
          .read(resultsRepositoryProvider)
          .saveSimulatedResult(
            uid: user.uid,
            sampleState: sampleState,
          );
      ref.read(activeResultProvider.notifier).setResult(saved);
      state = const AsyncData(null);
      return saved;
    } catch (e, st) {
      state = AsyncError(
        'Could not save the sample result right now. Please try again.',
        st,
      );
      return null;
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}

final scanControllerProvider =
    NotifierProvider<ScanController, AsyncValue<void>>(ScanController.new);
