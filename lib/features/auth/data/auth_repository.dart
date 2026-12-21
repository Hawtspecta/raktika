import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'user_profile.dart';

/// Repository wrapping all Firebase Auth and Google Sign-In v7 operations.
/// Widgets never call Firebase or GoogleSignIn directly.
class AuthRepository {
  AuthRepository({
    required FirebaseAuth firebaseAuth,
    required this._firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  bool _googleInitialized = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Streams the signed-in user's profile document from `users/{uid}`.
  Stream<AvvareUserProfile?> watchUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AvvareUserProfile.fromDoc(doc);
    });
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    // On Android with google-services.json containing client_type 3 (Web OAuth
    // client), no clientId or serverClientId needs to be passed in Dart.
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await ensureUserDocument(firestore: _firestore, user: user);
    }
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
      }
      await ensureUserDocument(
        firestore: _firestore,
        user: user,
        fallbackDisplayName: trimmedName,
      );
    }
  }

  /// Uses `signInWithPopup` on web and the google_sign_in v7 API on mobile
  /// (`initialize` + `authenticate`).
  /// Returns `false` if the user canceled the Google account picker.
  Future<bool> signInWithGoogle() async {
    if (kIsWeb) {
      try {
        final userCred = await _auth.signInWithPopup(GoogleAuthProvider());
        final user = userCred.user;
        if (user != null) {
          await ensureUserDocument(firestore: _firestore, user: user);
        }
        return true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    }

    await _ensureGoogleInitialized();
    if (!_googleSignIn.supportsAuthenticate()) {
      throw FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'Google sign-in is not supported on this platform.',
      );
    }

    try {
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-credential',
          message: 'Could not verify your Google account token. Please try again.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _auth.signInWithCredential(credential);
      final user = userCred.user;
      if (user != null) {
        await ensureUserDocument(
          firestore: _firestore,
          user: user,
          fallbackDisplayName: account.displayName,
        );
      }
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return false;
      }
      throw FirebaseAuthException(
        code: 'google-sign-in-failed',
        message: e.description ??
            'Google sign-in could not be completed. Please try again.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
    } catch (_) {
      // Ignore Google sign-out errors if user signed in via email/password.
    }
    await _auth.signOut();
  }
}
