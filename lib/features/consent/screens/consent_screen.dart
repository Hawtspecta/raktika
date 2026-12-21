import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/consent_providers.dart';

/// Screen 3: Consent — rebuilt natively from Stitch layout.
/// Explains exactly what is stored in Firestore and confirms photos stay on device.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consentControllerProvider);
    final isLoading = state.isLoading;
    final error = state.hasError ? state.error.toString() : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: AvvarePageContainer(
            maxWidth: 680,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AvvareConceptBadge(),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => ref
                            .read(authControllerProvider.notifier)
                            .signOut(),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AvvareSpacing.minTapTarget,
                        AvvareSpacing.minTapTarget,
                      ),
                    ),
                    child: Text(
                      'Log out',
                      style: AvvareTextStyles.label.copyWith(
                        color: AvvareColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AvvareSpacing.lg),
              Text(
                'Your privacy & data',
                style: AvvareTextStyles.display,
              ),
              const SizedBox(height: AvvareSpacing.sm),
              Text(
                'Before you begin, here is what this concept demo stores and why.',
                style: AvvareTextStyles.body,
              ),
              const SizedBox(height: AvvareSpacing.xxl),
              AvvareCard(
                color: AvvareColors.surfaceRose,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.lock_outline_rounded,
                      title: 'What is stored',
                      body:
                          'Your name, email, consent timestamp, and simulated sample test entries (date, sample state, and a simulated flag).',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AvvareSpacing.lg),
                      child: Divider(),
                    ),
                    _InfoRow(
                      icon: Icons.phone_android_rounded,
                      title: 'Photos stay on your phone',
                      body:
                          'Strip photos you capture or select stay on this device only. This demo never uploads photos to cloud storage.',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AvvareSpacing.lg),
                      child: Divider(),
                    ),
                    _InfoRow(
                      icon: Icons.visibility_off_outlined,
                      title: 'Why we store it',
                      body:
                          'Only to show your demo test history inside your account. You can delete all your data or your account at any time from Profile.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AvvareSpacing.xl),
              if (error != null) ...[
                AvvareErrorBanner(message: error),
                const SizedBox(height: AvvareSpacing.lg),
              ],
              InkWell(
                onTap: isLoading
                    ? null
                    : () => setState(() => _accepted = !_accepted),
                borderRadius: BorderRadius.circular(AvvareRadius.control),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AvvareSpacing.minTapTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AvvareSpacing.sm,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _accepted,
                          onChanged: isLoading
                              ? null
                              : (val) =>
                                  setState(() => _accepted = val ?? false),
                        ),
                        const SizedBox(width: AvvareSpacing.sm),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              'I understand this is a simulated demo, how my data is stored, and agree to continue.',
                              style: AvvareTextStyles.caption.copyWith(
                                color: AvvareColors.text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AvvareSpacing.xl),
              AvvarePrimaryButton(
                label: 'Agree and continue',
                isLoading: isLoading,
                onPressed: _accepted
                    ? () => ref
                        .read(consentControllerProvider.notifier)
                        .acceptConsent()
                    : null,
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AvvareColors.iconRose,
            borderRadius: BorderRadius.circular(AvvareRadius.iconTile),
          ),
          child: Icon(icon, color: AvvareColors.primary, size: 20),
        ),
        const SizedBox(width: AvvareSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AvvareTextStyles.bodyStrong),
              const SizedBox(height: AvvareSpacing.xs),
              Text(body, style: AvvareTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}
