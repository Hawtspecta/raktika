import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pure representation of the auth + consent state used by the router guard.
/// Kept free of Firebase dependencies so routing rules are cleanly unit-testable.
@immutable
class AuthGateState {
  const AuthGateState({
    required this.isLoading,
    required this.isSignedIn,
    required this.hasConsent,
  });

  final bool isLoading;
  final bool isSignedIn;
  final bool hasConsent;
}

/// Canonical route paths for the Avvare concept demo.
abstract final class AvvareRoutes {
  static const String loading = '/loading';
  static const String welcome = '/welcome';
  static const String auth = '/auth';
  static const String consent = '/consent';
  static const String home = '/home';
  static const String testInstructions = '/test/instructions';
  static const String testTimer = '/test/timer';
  static const String scan = '/scan';
  static const String result = '/result';
  static const String history = '/history';
  static const String profile = '/profile';
}

/// Pure redirect function enforcing section 5 routing rules:
/// - Signed-out users can see only Welcome and authentication.
/// - Signed-in users without consent go to Consent.
/// - Signed-in users with consent go to the app (default: Home).
String? computeAvvareRedirect({
  required AuthGateState gate,
  required String location,
}) {
  if (gate.isLoading) {
    return location == AvvareRoutes.loading ? null : AvvareRoutes.loading;
  }

  final isAuthRoute =
      location == AvvareRoutes.welcome || location == AvvareRoutes.auth;

  if (!gate.isSignedIn) {
    return isAuthRoute ? null : AvvareRoutes.welcome;
  }

  if (!gate.hasConsent) {
    return location == AvvareRoutes.consent ? null : AvvareRoutes.consent;
  }

  // Signed in with consent: leave loading/welcome/auth/consent for Home.
  if (location == AvvareRoutes.loading ||
      isAuthRoute ||
      location == AvvareRoutes.consent) {
    return AvvareRoutes.home;
  }

  return null;
}

/// Notifier bridge so GoRouter refreshes whenever Riverpod auth/consent changes.
class RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

/// Placeholder provider overridden or watched by `router.dart`.
final routerRefreshProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier();
  ref.onDispose(notifier.dispose);
  return notifier;
});
