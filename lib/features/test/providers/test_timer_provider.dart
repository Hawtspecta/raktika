import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';

@immutable
class TestTimerState {
  const TestTimerState({
    required this.totalDuration,
    required this.remaining,
    required this.isRunning,
  });

  final Duration totalDuration;
  final Duration remaining;
  final bool isRunning;

  bool get isComplete => remaining <= Duration.zero;

  double get progress {
    if (totalDuration.inMilliseconds <= 0) return 1.0;
    final elapsed = totalDuration.inMilliseconds - remaining.inMilliseconds;
    return (elapsed / totalDuration.inMilliseconds).clamp(0.0, 1.0);
  }

  /// Formatted as `MM:SS` for the timer ring display.
  String get formattedRemaining {
    final safeSeconds = remaining.inSeconds < 0 ? 0 : remaining.inSeconds;
    final minutes = (safeSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (safeSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  TestTimerState tickOneSecond() {
    if (!isRunning || isComplete) return this;
    final next = remaining - const Duration(seconds: 1);
    if (next <= Duration.zero) {
      return TestTimerState(
        totalDuration: totalDuration,
        remaining: Duration.zero,
        isRunning: false,
      );
    }
    return TestTimerState(
      totalDuration: totalDuration,
      remaining: next,
      isRunning: true,
    );
  }

  TestTimerState copyWith({
    Duration? remaining,
    bool? isRunning,
  }) {
    return TestTimerState(
      totalDuration: totalDuration,
      remaining: remaining ?? this.remaining,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

/// Pure testable controller backing the countdown timer screen.
class TestTimerController extends Notifier<TestTimerState> {
  Timer? _timer;

  @override
  TestTimerState build() {
    ref.onDispose(_cancelTimer);
    return const TestTimerState(
      totalDuration: AvvareConstants.demoTimerDuration,
      remaining: AvvareConstants.demoTimerDuration,
      isRunning: false,
    );
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void start() {
    if (state.isComplete || state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = state.tickOneSecond();
      state = next;
      if (next.isComplete) {
        _cancelTimer();
      }
    });
  }

  void reset({Duration duration = AvvareConstants.demoTimerDuration}) {
    _cancelTimer();
    state = TestTimerState(
      totalDuration: duration,
      remaining: duration,
      isRunning: false,
    );
  }
}

final testTimerProvider =
    NotifierProvider.autoDispose<TestTimerController, TestTimerState>(
  TestTimerController.new,
);
