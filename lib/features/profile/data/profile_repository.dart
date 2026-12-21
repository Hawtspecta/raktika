import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Handles deleting user Firestore data (including the `tests` subcollection)
/// and deleting the Firebase Auth account (with re-authentication support).
class ProfileRepository {
  ProfileRepository({
    required this._firestore,
    required FirebaseAuth firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  /// Deletes all documents inside `users/{uid}/tests` in batches, then deletes
  /// the parent `users/{uid}` document.
  ///
  /// Firestore does NOT automatically delete subcollections when deleting a
  /// parent document, so we explicitly delete every test document first.
  Future<void> deleteUserData(String uid) async {
    final userDoc = _firestore.collection('users').doc(uid);
    final testsCollection = userDoc.collection('tests');

    while (true) {
      final snapshot = await testsCollection.limit(400).get();
      if (snapshot.docs.isEmpty) break;
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }

    await userDoc.delete();
  }

  /// Deletes all user data and then deletes the Firebase Auth account.
  /// May throw `FirebaseAuthException(code: 'requires-recent-login')`.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No signed-in user found.',
      );
    }

    await deleteUserData(user.uid);
    await user.delete();
  }

  /// Re-authenticates the signed-in user with email + password.
  Future<void> reauthenticateWithPassword({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  /// Re-authenticates the signed-in user with Google (popup on web, v7 on mobile).
  Future<bool> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    if (kIsWeb) {
      try {
        await user.reauthenticateWithPopup(GoogleAuthProvider());
        return true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    }
    await _googleSignIn.initialize();
    try {
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return false;
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await user.reauthenticateWithCredential(credential);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
  }

  bool get isPasswordUser {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'password');
  }
}
