import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../results/models/test_result.dart';

/// Handles on-device strip photo picking and SIMULATED result generation.
/// No images are ever uploaded to the cloud.
class StripScannerService {
  StripScannerService({ImagePicker? picker, math.Random? random})
      : _picker = picker ?? ImagePicker(),
        _random = random ?? math.Random();

  final ImagePicker _picker;
  final math.Random _random;

  Future<XFile?> pickImage(ImageSource source) {
    return _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
      requestFullMetadata: false,
    );
  }

  /// Android recovery for MainActivity destruction while camera intent is open.
  Future<XFile?> retrieveLostImage() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    final response = await _picker.retrieveLostData();
    if (response.isEmpty || response.files == null || response.files!.isEmpty) {
      return null;
    }
    return response.files!.first;
  }

  /// Simulates strip analysis — NO real algorithm exists in this demo.
  /// Always returns one of the qualitative demo states only.
  Future<SampleState> simulateAnalysis() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final pick = _random.nextInt(SampleState.values.length);
    return SampleState.values[pick];
  }
}
