import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../providers/scan_providers.dart';

/// Screen 6: Scan strip — rebuilt natively from Stitch layout.
/// Photos stay strictly on the device; no Cloud Storage is used.
class ScanStripScreen extends ConsumerStatefulWidget {
  const ScanStripScreen({super.key});

  @override
  ConsumerState<ScanStripScreen> createState() => _ScanStripScreenState();
}

class _ScanStripScreenState extends ConsumerState<ScanStripScreen> {
  XFile? _selectedImage;
  String? _pickerError;

  @override
  void initState() {
    super.initState();
    _checkLostData();
  }

  Future<void> _checkLostData() async {
    try {
      final lost =
          await ref.read(stripScannerServiceProvider).retrieveLostImage();
      if (!mounted || lost == null) return;
      setState(() {
        _selectedImage = lost;
        _pickerError = null;
      });
    } catch (_) {
      // Ignore recovery failures silently; user can still pick/capture manually.
    }
  }

  Future<void> _pick(ImageSource source) async {
    ref.read(scanControllerProvider.notifier).clearError();
    setState(() => _pickerError = null);

    try {
      final picked =
          await ref.read(stripScannerServiceProvider).pickImage(source);
      if (!mounted || picked == null) return;
      setState(() => _selectedImage = picked);
    } on PlatformException catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError = source == ImageSource.camera
            ? 'Camera access is unavailable. Please allow camera permission or choose a photo from your gallery.'
            : 'Could not open your gallery. Please check photo permission and try again.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError =
            'Could not load that image. Please try again with a different photo.';
      });
    }
  }

  Future<void> _analyze() async {
    final result =
        await ref.read(scanControllerProvider.notifier).runSimulatedScan();
    if (!mounted || result == null) return;
    context.pushReplacement(AvvareRoutes.result);
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanControllerProvider);
    final isProcessing = scanState.isLoading;
    final errorMessage = _pickerError ??
        (scanState.hasError ? scanState.error.toString() : null);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AvvareSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AvvareBackButton(
                    tooltip: 'Go back',
                    onPressed: isProcessing
                        ? () {}
                        : () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AvvareRoutes.home);
                            }
                          },
                  ),
                  Text('Scan strip', style: AvvareTextStyles.title),
                  const SizedBox(width: AvvareSpacing.minTapTarget),
                ],
              ),
              const SizedBox(height: AvvareSpacing.lg),
              // Viewfinder / preview card with framing guide overlay
              AspectRatio(
                aspectRatio: 3 / 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AvvareRadius.card),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_selectedImage != null)
                        FutureBuilder<Uint8List>(
                          future: _selectedImage!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return const _PlaceholderViewfinder(
                                hasError: true,
                              );
                            }
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AvvareColors.primary,
                                  strokeWidth: 2.5,
                                ),
                              );
                            }
                            return Image.memory(
                              snapshot.data!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const _PlaceholderViewfinder(
                                hasError: true,
                              ),
                            );
                          },
                        )
                      else
                        const _PlaceholderViewfinder(),
                      // Framing guide overlay
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 108,
                            height: 264,
                            padding: const EdgeInsets.symmetric(
                              vertical: AvvareSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AvvareRadius.card),
                              border: Border.all(
                                color: AvvareColors.primary,
                                width: 2,
                              ),
                              color: AvvareColors.surface.withValues(alpha: 0.14),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _GuideLine(),
                                _GuideLine(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (isProcessing)
                        Container(
                          color: AvvareColors.overlayScrim,
                          alignment: Alignment.center,
                          child: AvvareCard(
                            color: AvvareColors.surface,
                            padding: const EdgeInsets.all(AvvareSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: AvvareColors.primary,
                                  strokeWidth: 2.5,
                                ),
                                const SizedBox(height: AvvareSpacing.lg),
                                Text(
                                  'Simulating result...',
                                  style: AvvareTextStyles.bodyStrong,
                                ),
                                const SizedBox(height: AvvareSpacing.xs),
                                Text(
                                  'No real strip analysis is performed in this demo.',
                                  textAlign: TextAlign.center,
                                  style: AvvareTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AvvareSpacing.lg),
              AvvareCard(
                color: AvvareColors.surfaceCream,
                padding: const EdgeInsets.all(AvvareSpacing.lg),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      color: AvvareColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: AvvareSpacing.md),
                    Expanded(
                      child: Text(
                        _selectedImage == null
                            ? 'Align the strip inside the guide in bright, even light. Photos stay on your device only.'
                            : 'Check that your strip sits inside the guide, then continue for a simulated sample result.',
                        style: AvvareTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AvvareSpacing.md),
                AvvareErrorBanner(message: errorMessage),
              ],
              const SizedBox(height: AvvareSpacing.xl),
              if (_selectedImage == null) ...[
                AvvarePrimaryButton(
                  label: 'Capture strip',
                  icon: const Icon(
                    Icons.photo_camera_outlined,
                    size: 20,
                    color: AvvareColors.onPrimary,
                  ),
                  onPressed: isProcessing ? null : () => _pick(ImageSource.camera),
                ),
                const SizedBox(height: AvvareSpacing.md),
                AvvareSecondaryButton(
                  label: 'Choose from gallery',
                  onPressed:
                      isProcessing ? null : () => _pick(ImageSource.gallery),
                ),
              ] else ...[
                AvvarePrimaryButton(
                  label: 'See simulated result',
                  isLoading: isProcessing,
                  onPressed: isProcessing ? null : _analyze,
                ),
                const SizedBox(height: AvvareSpacing.md),
                AvvareSecondaryButton(
                  label: 'Retake photo',
                  onPressed: isProcessing
                      ? null
                      : () => setState(() => _selectedImage = null),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderViewfinder extends StatelessWidget {
  const _PlaceholderViewfinder({this.hasError = false});

  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AvvareColors.surfaceRose,
        border: Border.all(color: AvvareColors.border, width: 1),
        borderRadius: BorderRadius.circular(AvvareRadius.card),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AvvareSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasError ? Icons.broken_image_outlined : Icons.crop_free_rounded,
            size: 36,
            color: AvvareColors.primary,
          ),
          const SizedBox(height: AvvareSpacing.sm),
          Text(
            hasError
                ? 'Could not preview image'
                : 'Strip photo preview',
            textAlign: TextAlign.center,
            style: AvvareTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _GuideLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 4,
      decoration: BoxDecoration(
        color: AvvareColors.primary,
        borderRadius: BorderRadius.circular(AvvareRadius.pill),
      ),
    );
  }
}
