import 'package:avvare_demo/core/constants.dart';
import 'package:avvare_demo/core/theme.dart';
import 'package:avvare_demo/features/auth/screens/welcome_screen.dart';
import 'package:avvare_demo/features/results/models/test_result.dart';
import 'package:avvare_demo/features/results/providers/results_providers.dart';
import 'package:avvare_demo/features/results/screens/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedActiveResult extends ActiveResultNotifier {
  _FixedActiveResult(this.result);
  final TestResult result;

  @override
  TestResult? build() => result;
}

void main() {
  testWidgets('WelcomeScreen shows Concept demo badge and 3 steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAvvareTheme(),
        home: const WelcomeScreen(),
      ),
    );

    expect(find.text(AvvareConstants.conceptBadge), findsOneWidget);
    expect(find.text('Take the Test'), findsOneWidget);
    expect(find.text('Get Results'), findsOneWidget);
    expect(find.text('Understand'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('ResultScreen always displays required health disclaimers', (
    tester,
  ) async {
    final fakeResult = TestResult(
      id: 'demo-1',
      createdAt: DateTime(2026, 12, 21),
      sampleState: SampleState.sampleB,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeResultProvider.overrideWith(() => _FixedActiveResult(fakeResult)),
          latestResultProvider.overrideWithValue(AsyncData(fakeResult)),
        ],
        child: MaterialApp(
          theme: buildAvvareTheme(),
          home: const ResultScreen(),
        ),
      ),
    );

    expect(find.text(AvvareConstants.sampleResultLabel), findsOneWidget);
    expect(find.text(AvvareConstants.notADiagnosisText), findsOneWidget);
    expect(find.text('Sample B'), findsOneWidget);
  });

  testWidgets('WelcomeScreen renders cleanly at laptop width (1280x800)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAvvareTheme(),
        home: const WelcomeScreen(),
      ),
    );

    expect(find.text('Take the Test'), findsOneWidget);
    expect(find.text('Get Results'), findsOneWidget);
    expect(find.text('Understand'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
