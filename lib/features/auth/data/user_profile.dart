import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// User profile document stored at `users/{uid}`.
@immutable
class AvvareUserProfile {
  const AvvareUserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.consentAcceptedAt,
    required this.consentVersion,
    required this.createdAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final DateTime? consentAcceptedAt;
  final String? consentVersion;
  final DateTime? createdAt;

  bool get hasAcceptedConsent =>
      consentAcceptedAt != null && consentVersion != null;

  factory AvvareUserProfile.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AvvareUserProfile(
      uid: doc.id,
      displayName: (data['displayName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      consentAcceptedAt: _toDate(data['consentAcceptedAt']),
      consentVersion: data['consentVersion'] as String?,
      createdAt: _toDate(data['createdAt']),
    );
  }

  static DateTime? _toDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}

/// Maps Firebase Auth / Google Sign-In errors to calm, plain-language messages.
String readableAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address (for example, name@domain.in).';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'That email or password does not match our records. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Try logging in instead.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'network-request-failed':
        return 'Could not reach the server. Check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts right now. Please wait a moment and try again.';
      case 'requires-recent-login':
        return 'For your privacy, please sign in again before deleting your account.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled right now.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      default:
        return error.message ?? 'Something went wrong while signing in. Please try again.';
    }
  }
  return error.toString().replaceFirst('Exception: ', '');
}

/// Helper to create/update the base `users/{uid}` document after sign-in.
Future<void> ensureUserDocument({
  required FirebaseFirestore firestore,
  required User user,
  String? fallbackDisplayName,
}) async {
  final docRef = firestore.collection('users').doc(user.uid);
  final existing = await docRef.get();
  if (existing.exists) {
    return;
  }

  final name = (user.displayName?.trim().isNotEmpty ?? false)
      ? user.displayName!.trim()
      : (fallbackDisplayName?.trim().isNotEmpty ?? false)
          ? fallbackDisplayName!.trim()
          : user.email?.split('@').first ?? 'Avvare user';

  await docRef.set({
    'displayName': name,
    'email': user.email ?? '',
    'consentAcceptedAt': null,
    'consentVersion': null,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
