import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/results_repository.dart';
import '../models/test_result.dart';

final resultsRepositoryProvider = Provider<ResultsRepository>((ref) {
  return ResultsRepository(firestore: ref.watch(firestoreProvider));
});

/// Streams the signed-in user's test history (newest first).
final historyStreamProvider = StreamProvider<List<TestResult>>((ref) {
  final user = ref.watch(authStateChangesProvider).asData?.value;
  if (user == null) {
    return Stream.value(const []);
  }
  return ref.watch(resultsRepositoryProvider).watchHistory(user.uid);
});

/// Convenience provider exposing the latest simulated result (or null).
final latestResultProvider = Provider<AsyncValue<TestResult?>>((ref) {
  final history = ref.watch(historyStreamProvider);
  return history.whenData((list) => list.isEmpty ? null : list.first);
});

/// Holds the most recently saved/selected result for display on ResultScreen.
class ActiveResultNotifier extends Notifier<TestResult?> {
  @override
  TestResult? build() => null;

  void setResult(TestResult result) => state = result;
  void clear() => state = null;
}

final activeResultProvider =
    NotifierProvider<ActiveResultNotifier, TestResult?>(
  ActiveResultNotifier.new,
);
