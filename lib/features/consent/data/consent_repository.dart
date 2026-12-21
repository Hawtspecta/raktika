import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants.dart';

/// Writes consent acceptance metadata to `users/{uid}`.
class ConsentRepository {
  ConsentRepository({required this._firestore});

  final FirebaseFirestore _firestore;

  Future<void> acceptConsent({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    await _firestore.collection('users').doc(uid).set(
      {
        'displayName': displayName,
        'email': email,
        'consentAcceptedAt': FieldValue.serverTimestamp(),
        'consentVersion': AvvareConstants.consentVersion,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
