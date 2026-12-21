import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/test_result.dart';

/// Reads and writes simulated test entries under `users/{uid}/tests/{testId}`.
class ResultsRepository {
  ResultsRepository({required this._firestore});

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _testsRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('tests');
  }

  /// Watches all past test entries for a user, newest first.
  Stream<List<TestResult>> watchHistory(String uid) {
    return _testsRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(TestResult.fromDoc).toList());
  }

  /// Saves a simulated test result and returns the stored model with ID.
  Future<TestResult> saveSimulatedResult({
    required String uid,
    required SampleState sampleState,
  }) async {
    final docRef = _testsRef(uid).doc();
    final now = DateTime.now();
    await docRef.set({
      'createdAt': FieldValue.serverTimestamp(),
      'sampleState': sampleState.label,
      'isSimulated': true,
    });
    return TestResult(
      id: docRef.id,
      createdAt: now,
      sampleState: sampleState,
      isSimulated: true,
    );
  }
}
