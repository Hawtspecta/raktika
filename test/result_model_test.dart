import 'package:avvare_demo/features/results/models/test_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SampleState & TestResult', () {
    test('maps only qualitative demo states and defaults unknown to Unreadable',
        () {
      expect(SampleState.fromLabel('Sample A'), SampleState.sampleA);
      expect(SampleState.fromLabel('Sample B'), SampleState.sampleB);
      expect(SampleState.fromLabel('Unreadable'), SampleState.unreadable);
      expect(SampleState.fromLabel('Sample C'), SampleState.unreadable);
      expect(SampleState.fromLabel(null), SampleState.unreadable);
    });

    test('toFirestore always writes isSimulated: true and allowed keys only', () {
      final result = TestResult(
        id: 't1',
        createdAt: DateTime(2026, 12, 21),
        sampleState: SampleState.sampleA,
      );
      final data = result.toFirestore();
      expect(data.keys.toSet(), {'createdAt', 'sampleState', 'isSimulated'});
      expect(data['sampleState'], 'Sample A');
      expect(data['isSimulated'], isTrue);
    });

    test('every sample state includes plain-language explanation and next steps',
        () {
      for (final state in SampleState.values) {
        expect(state.headline, isNotEmpty);
        expect(state.explanation, isNotEmpty);
        expect(state.nextSteps, isNotEmpty);
      }
    });

    test('rejects non-simulated TestResult via assertion', () {
      expect(
        () => TestResult(
          id: 'bad',
          createdAt: DateTime(2026, 12, 21),
          sampleState: SampleState.sampleA,
          isSimulated: false,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
