import 'package:avvare_demo/features/test/providers/test_timer_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestTimerState', () {
    test('formats remaining duration as MM:SS', () {
      const state = TestTimerState(
        totalDuration: Duration(seconds: 75),
        remaining: Duration(seconds: 75),
        isRunning: true,
      );
      expect(state.formattedRemaining, '01:15');
      expect(state.progress, 0.0);
      expect(state.isComplete, isFalse);
    });

    test('ticks down one second and computes progress', () {
      const initial = TestTimerState(
        totalDuration: Duration(seconds: 10),
        remaining: Duration(seconds: 10),
        isRunning: true,
      );
      final after = initial.tickOneSecond();
      expect(after.remaining, const Duration(seconds: 9));
      expect(after.formattedRemaining, '00:09');
      expect(after.progress, closeTo(0.1, 0.0001));
      expect(after.isComplete, isFalse);
    });

    test('stops at zero and marks complete', () {
      const oneSecondLeft = TestTimerState(
        totalDuration: Duration(seconds: 10),
        remaining: Duration(seconds: 1),
        isRunning: true,
      );
      final done = oneSecondLeft.tickOneSecond();
      expect(done.remaining, Duration.zero);
      expect(done.isRunning, isFalse);
      expect(done.isComplete, isTrue);
      expect(done.progress, 1.0);
      expect(done.formattedRemaining, '00:00');
    });

    test('does not tick when paused', () {
      const paused = TestTimerState(
        totalDuration: Duration(seconds: 10),
        remaining: Duration(seconds: 5),
        isRunning: false,
      );
      final next = paused.tickOneSecond();
      expect(next.remaining, const Duration(seconds: 5));
    });
  });
}
