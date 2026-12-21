import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Qualitative demo states ONLY (section 3 rules — no clinical thresholds,
/// no diagnostic labels, no "lab-accurate" claims).
enum SampleState {
  sampleA('Sample A'),
  sampleB('Sample B'),
  unreadable('Unreadable');

  const SampleState(this.label);

  final String label;

  static SampleState fromLabel(String? raw) {
    return switch (raw) {
      'Sample A' => SampleState.sampleA,
      'Sample B' => SampleState.sampleB,
      'Unreadable' => SampleState.unreadable,
      _ => SampleState.unreadable,
    };
  }

  /// Short calm headline used on Result and Home cards.
  String get headline => switch (this) {
        SampleState.sampleA => 'Demo state: Sample A',
        SampleState.sampleB => 'Demo state: Sample B',
        SampleState.unreadable => 'Demo state: Unreadable',
      };

  /// One-line history summary.
  String get summary => switch (this) {
        SampleState.sampleA => 'Simulated entry · calm example reading',
        SampleState.sampleB => 'Simulated entry · alternate example reading',
        SampleState.unreadable => 'Simulated entry · retake recommended',
      };

  /// Plain-language explanation of what this placeholder demo state represents.
  String get explanation => switch (this) {
        SampleState.sampleA =>
          'This is a placeholder demo state showing how Avvare would summarize a test in calm, everyday language without overwhelming numbers or clinical jargon.',
        SampleState.sampleB =>
          'This is an alternate placeholder demo state showing how a different simulated outcome would be presented clearly and reassuringly.',
        SampleState.unreadable =>
          'This placeholder demo state shows what you would see if a strip photo could not be read clearly—for example, due to low lighting, glare, or blur.',
      };

  /// Calm, non-diagnostic next steps.
  List<String> get nextSteps => switch (this) {
        SampleState.sampleA => const [
            'Note how you are feeling today (sleep, energy, or cycle notes) in a personal journal.',
            'Continue observing patterns over time rather than relying on a single entry.',
            'Talk to a doctor or gynaecologist if you have symptoms or questions.',
          ],
        SampleState.sampleB => const [
            'Keep track of any changes you notice over the coming days.',
            'Review your past demo entries in History to see how entries appear over time.',
            'Reach out to a doctor if you would like personal medical advice.',
          ],
        SampleState.unreadable => const [
            'Place the strip flat in bright, even light without shadows or glare.',
            'Hold your phone steady directly above the strip and align it inside the guide.',
            'Retake the photo or speak with a doctor if you have concerns about your symptoms.',
          ],
      };
}

/// Firestore document model for `users/{uid}/tests/{testId}`.
/// Always simulated in this concept demo (`isSimulated == true`).
@immutable
class TestResult {
  const TestResult({
    required this.id,
    required this.createdAt,
    required this.sampleState,
    this.isSimulated = true,
  }) : assert(isSimulated, 'Demo test results must always be marked simulated.');

  final String id;
  final DateTime createdAt;
  final SampleState sampleState;
  final bool isSimulated;

  factory TestResult.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawDate = data['createdAt'];
    final createdAt = rawDate is Timestamp
        ? rawDate.toDate()
        : rawDate is DateTime
            ? rawDate
            : DateTime.now();

    return TestResult(
      id: doc.id,
      createdAt: createdAt,
      sampleState: SampleState.fromLabel(data['sampleState'] as String?),
      isSimulated: (data['isSimulated'] as bool?) ?? true,
    );
  }

  Map<String, Object> toFirestore() {
    return {
      'createdAt': FieldValue.serverTimestamp(),
      'sampleState': sampleState.label,
      'isSimulated': true,
    };
  }
}
