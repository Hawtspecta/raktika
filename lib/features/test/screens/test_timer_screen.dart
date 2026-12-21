import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../providers/test_timer_provider.dart';

/// Screen 5b: Test timer — rebuilt natively from Stitch layout.
/// Duration comes from a single placeholder constant (`AvvareConstants.demoTimerDuration`).
class TestTimerScreen extends ConsumerStatefulWidget {
  const TestTimerScreen({super.key});

  @override
  ConsumerState<TestTimerScreen> createState() => _TestTimerScreenState();
}

class _TestTimerScreenState extends ConsumerState<TestTimerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(testTimerProvider.notifier).start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(testTimerProvider);

    return Scaffold(
      body: SafeArea(
        child: AvvarePageContainer(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AvvareBackButton(
                    tooltip: 'Go back to instructions',
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AvvareRoutes.home);
                      }
                    },
                  ),
                  const Flexible(
                    child: AvvareConceptBadge(
                      label: AvvareConstants.timerDurationLabel,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AvvareSpacing.xxl),
                      SizedBox(
                        width: 224,
                        height: 224,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size.square(224),
                              painter: _TimerRingPainter(
                                progress: timer.progress,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  timer.formattedRemaining,
                                  style: AvvareTextStyles.timer,
                                ),
                                const SizedBox(height: AvvareSpacing.xs),
                                Text(
                                  timer.isComplete ? 'Ready' : 'Remaining',
                                  style: AvvareTextStyles.caption,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AvvareSpacing.xxl),
                      Text(
                        timer.isComplete
                            ? 'Ready to scan'
                            : 'Keep the strip flat',
                        textAlign: TextAlign.center,
                        style: AvvareTextStyles.display,
                      ),
                      const SizedBox(height: AvvareSpacing.sm),
                      Text(
                        timer.isComplete
                            ? 'The placeholder demo timer is complete. Continue to scan your strip.'
                            : 'Leave the strip undisturbed on a clean, dry surface until the timer finishes.',
                        textAlign: TextAlign.center,
                        style: AvvareTextStyles.body,
                      ),
                      const SizedBox(height: AvvareSpacing.xl),
                      AvvareCard(
                        color: AvvareColors.surfaceCream,
                        padding: const EdgeInsets.all(AvvareSpacing.lg),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              color: AvvareColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: AvvareSpacing.md),
                            Expanded(
                              child: Text(
                                timer.isComplete
                                    ? 'Tap "Scan strip" below to capture or pick a photo.'
                                    : 'The scan button unlocks automatically once the countdown reaches zero.',
                                style: AvvareTextStyles.caption,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AvvareSpacing.lg),
              AvvarePrimaryButton(
                label: 'Scan strip',
                onPressed: timer.isComplete
                    ? () => context.push(AvvareRoutes.scan)
                    : null,
              ),
              const SizedBox(height: AvvareSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () => context.go(AvvareRoutes.home),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AvvareSpacing.minTapTarget,
                      AvvareSpacing.minTapTarget,
                    ),
                  ),
                  child: Text(
                    'Cancel test',
                    style: AvvareTextStyles.label.copyWith(
                      color: AvvareColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  _TimerRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;

    final trackPaint = Paint()
      ..color = AvvareColors.badge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    final progressPaint = Paint()
      ..color = AvvareColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
