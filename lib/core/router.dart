import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/providers/auth_providers.dart';
import '../features/auth/screens/auth_screen.dart';
import '../features/auth/screens/welcome_screen.dart';
import '../features/consent/screens/consent_screen.dart';
import '../features/history/screens/history_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/results/screens/result_screen.dart';
import '../features/scan/screens/scan_strip_screen.dart';
import '../features/test/screens/home_screen.dart';
import '../features/test/screens/test_instructions_screen.dart';
import '../features/test/screens/test_timer_screen.dart';
import 'router_guard.dart';
import 'widgets/main_shell.dart';
import 'widgets/shared_widgets.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(routerRefreshProvider);

  ref.listen<AuthGateState>(authGateStateProvider, (_, _) {
    refreshNotifier.trigger();
  });

  return GoRouter(
    initialLocation: AvvareRoutes.welcome,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final gate = ref.read(authGateStateProvider);
      return computeAvvareRedirect(
        gate: gate,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(
        path: AvvareRoutes.loading,
        builder: (_, _) => const Scaffold(
          body: AvvareLoadingView(message: 'Loading Avvare...'),
        ),
      ),
      GoRoute(
        path: AvvareRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AvvareRoutes.auth,
        builder: (_, state) => AuthScreen(
          initialSignUp: state.uri.queryParameters['mode'] == 'signup',
        ),
      ),
      GoRoute(
        path: AvvareRoutes.consent,
        builder: (_, _) => const ConsentScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AvvareMainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AvvareRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AvvareRoutes.history,
                builder: (_, _) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AvvareRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AvvareRoutes.testInstructions,
        builder: (_, _) => const TestInstructionsScreen(),
      ),
      GoRoute(
        path: AvvareRoutes.testTimer,
        builder: (_, _) => const TestTimerScreen(),
      ),
      GoRoute(
        path: AvvareRoutes.scan,
        builder: (_, _) => const ScanStripScreen(),
      ),
      GoRoute(
        path: AvvareRoutes.result,
        builder: (_, _) => const ResultScreen(),
      ),
    ],
  );
});
