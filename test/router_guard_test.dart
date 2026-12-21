import 'package:avvare_demo/core/router_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeAvvareRedirect', () {
    test('redirects to loading while auth or profile is loading', () {
      const gate = AuthGateState(
        isLoading: true,
        isSignedIn: false,
        hasConsent: false,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.home),
        AvvareRoutes.loading,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.loading),
        isNull,
      );
    });

    test('signed-out users can only see Welcome and Auth', () {
      const gate = AuthGateState(
        isLoading: false,
        isSignedIn: false,
        hasConsent: false,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.welcome),
        isNull,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.auth),
        isNull,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.home),
        AvvareRoutes.welcome,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.consent),
        AvvareRoutes.welcome,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.history),
        AvvareRoutes.welcome,
      );
    });

    test('signed-in users without consent are forced to Consent', () {
      const gate = AuthGateState(
        isLoading: false,
        isSignedIn: true,
        hasConsent: false,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.consent),
        isNull,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.home),
        AvvareRoutes.consent,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.welcome),
        AvvareRoutes.consent,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.auth),
        AvvareRoutes.consent,
      );
    });

    test('signed-in users with consent leave auth/consent for Home', () {
      const gate = AuthGateState(
        isLoading: false,
        isSignedIn: true,
        hasConsent: true,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.welcome),
        AvvareRoutes.home,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.auth),
        AvvareRoutes.home,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.consent),
        AvvareRoutes.home,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.home),
        isNull,
      );
      expect(
        computeAvvareRedirect(gate: gate, location: AvvareRoutes.scan),
        isNull,
      );
    });
  });
}
