/// App-wide non-secret constants.
abstract final class AvvareConstants {
  static const String appName = 'Avvare';
  static const String conceptBadge = 'Concept demo';
  static const String consentVersion = '1.0';

  /// PLACEHOLDER duration for the demo countdown timer.
  /// Replace with the real product wait time only after official guidance.
  static const Duration demoTimerDuration = Duration(seconds: 15);

  /// Label reminding users that the timer duration is a placeholder.
  static const String timerDurationLabel = 'Placeholder demo duration';

  /// Mandatory health-claim disclaimers (must appear on every result screen).
  static const String sampleResultLabel = 'Sample result, not a real reading';
  static const String notADiagnosisText =
      'This is not a diagnosis. Talk to a doctor about your symptoms.';
}
