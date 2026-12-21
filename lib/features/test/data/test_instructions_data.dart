import 'package:flutter/foundation.dart';

@immutable
class TestInstructionStep {
  const TestInstructionStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.illustration,
  });

  final int stepNumber;
  final String title;
  final String description;
  final StepIllustrationKind illustration;
}

enum StepIllustrationKind { collect, dip, layFlat, waitTimer }

const List<TestInstructionStep> avvareTestInstructions = [
  TestInstructionStep(
    stepNumber: 1,
    title: 'Collect a sample',
    description:
        'Use a clean, dry cup to collect a small urine sample privately at home. For this concept demo, you can simply step through.',
    illustration: StepIllustrationKind.collect,
  ),
  TestInstructionStep(
    stepNumber: 2,
    title: 'Dip the strip briefly',
    description:
        'Hold the test strip vertically in the cup up to the marked line, following the instructions printed on your kit.',
    illustration: StepIllustrationKind.dip,
  ),
  TestInstructionStep(
    stepNumber: 3,
    title: 'Lay the strip flat',
    description:
        'Place the strip flat on a clean, dry, non-absorbent surface away from direct sunlight or water.',
    illustration: StepIllustrationKind.layFlat,
  ),
  TestInstructionStep(
    stepNumber: 4,
    title: 'Wait for the timer',
    description:
        'Next, start the countdown timer. The scan button unlocks automatically when the placeholder demo timer finishes.',
    illustration: StepIllustrationKind.waitTimer,
  ),
];
