import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/avvare_icons.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/providers/auth_providers.dart';
import '../../results/providers/results_providers.dart';

/// Screen 4: Home — rebuilt natively from Stitch layout with `design.md` tokens.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _firstName(String? fullName, String? email) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return trimmed.split(RegExp(r'\s+')).first;
    }
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'there';
  }

  String _greetingPrefix(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateText = DateFormat('EEEE, d MMM').format(now);
    final profile = ref.watch(userProfileStreamProvider).asData?.value;
    final authUser = ref.watch(authStateChangesProvider).asData?.value;
    final latestAsync = ref.watch(latestResultProvider);

    final name = _firstName(
      profile?.displayName ?? authUser?.displayName,
      profile?.email ?? authUser?.email,
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AvvareSpacing.screenPadding,
            AvvareSpacing.xxl,
            AvvareSpacing.screenPadding,
            AvvareSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(dateText, style: AvvareTextStyles.caption),
              const SizedBox(height: AvvareSpacing.xs),
              Text(
                '${_greetingPrefix(now)}, $name',
                style: AvvareTextStyles.display,
              ),
              const SizedBox(height: AvvareSpacing.xl),
              // Start a test CTA card
              AvvareCard(
                color: AvvareColors.surfaceRose,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Start a test',
                                style: AvvareTextStyles.title,
                              ),
                              const SizedBox(height: AvvareSpacing.xs),
                              Text(
                                'Follow the calm step-by-step guide, timer, and demo strip scan.',
                                style: AvvareTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AvvareSpacing.md),
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AvvareColors.iconRose,
                            borderRadius: BorderRadius.circular(
                              AvvareRadius.iconTile,
                            ),
                          ),
                          child: const AvvareLucideIcon.droplets(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AvvareSpacing.lg),
                    AvvarePrimaryButton(
                      label: 'Start a test',
                      onPressed: () =>
                          context.push(AvvareRoutes.testInstructions),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AvvareSpacing.xl),
              Text('Latest result', style: AvvareTextStyles.bodyStrong),
              const SizedBox(height: AvvareSpacing.md),
              latestAsync.when(
                loading: () => const AvvareCard(
                  child: AvvareLoadingView(
                    message: 'Loading your latest demo result...',
                  ),
                ),
                error: (err, _) => AvvareErrorView(
                  message:
                      'Could not load your latest demo result. Please try again.',
                  onRetry: () => ref.invalidate(historyStreamProvider),
                ),
                data: (latest) {
                  if (latest == null) {
                    return AvvareEmptyView(
                      icon: Icons.science_outlined,
                      title: 'No sample results yet',
                      message:
                          'Start your first guided demo test to see how a simulated result appears here.',
                      actionLabel: 'Start a test',
                      onAction: () =>
                          context.push(AvvareRoutes.testInstructions),
                    );
                  }

                  final formattedDate =
                      DateFormat('d MMM yyyy').format(latest.createdAt);
                  return AvvareCard(
                    color: AvvareColors.surface,
                    borderColor: AvvareColors.border,
                    onTap: () {
                      ref
                          .read(activeResultProvider.notifier)
                          .setResult(latest);
                      context.push(AvvareRoutes.result);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                formattedDate,
                                style: AvvareTextStyles.label,
                              ),
                            ),
                            const SizedBox(width: AvvareSpacing.sm),
                            AvvareConceptBadge(
                              label: latest.sampleState.label,
                            ),
                          ],
                        ),
                        const SizedBox(height: AvvareSpacing.md),
                        Text(
                          AvvareConstants.sampleResultLabel,
                          style: AvvareTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AvvareColors.primary,
                          ),
                        ),
                        const SizedBox(height: AvvareSpacing.xs),
                        Text(
                          latest.sampleState.headline,
                          style: AvvareTextStyles.cardTitle,
                        ),
                        const SizedBox(height: AvvareSpacing.xs),
                        Text(
                          AvvareConstants.notADiagnosisText,
                          style: AvvareTextStyles.caption,
                        ),
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: AvvareSpacing.md),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'View next steps',
                              style: AvvareTextStyles.label.copyWith(
                                color: AvvareColors.primary,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: AvvareColors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
