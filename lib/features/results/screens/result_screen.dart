import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../providers/results_providers.dart';

/// Screen 7: Result — rebuilt natively from Stitch layout.
/// Always shows:
/// 1. "Sample result, not a real reading"
/// 2. Qualitative demo state only (Sample A / Sample B / Unreadable)
/// 3. "This is not a diagnosis. Talk to a doctor about your symptoms."
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeResult = ref.watch(activeResultProvider);
    final latestAsync = ref.watch(latestResultProvider);

    final result = activeResult ?? latestAsync.asData?.value;

    return Scaffold(
      body: SafeArea(
        child: result == null
            ? Padding(
                padding: const EdgeInsets.all(AvvareSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AvvareBackButton(
                        onPressed: () => context.go(AvvareRoutes.home),
                      ),
                    ),
                    const Spacer(),
                    AvvareEmptyView(
                      icon: Icons.analytics_outlined,
                      title: 'No sample result selected',
                      message:
                          'Start a demo test or pick an entry from History to view a simulated result.',
                      actionLabel: 'Back to Home',
                      onAction: () => context.go(AvvareRoutes.home),
                    ),
                    const Spacer(),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AvvareSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AvvareBackButton(
                          tooltip: 'Back to Home',
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AvvareRoutes.home);
                            }
                          },
                        ),
                        const Spacer(),
                        const AvvareConceptBadge(),
                      ],
                    ),
                    const SizedBox(height: AvvareSpacing.lg),
                    const AvvareSampleBanner(),
                    const SizedBox(height: AvvareSpacing.xl),
                    AvvareCard(
                      color: AvvareColors.surfacePink,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AvvareConceptBadge(
                                label: result.sampleState.label,
                              ),
                              Text(
                                DateFormat('d MMM yyyy')
                                    .format(result.createdAt),
                                style: AvvareTextStyles.caption,
                              ),
                            ],
                          ),
                          const SizedBox(height: AvvareSpacing.lg),
                          Text(
                            result.sampleState.headline,
                            style: AvvareTextStyles.display,
                          ),
                          const SizedBox(height: AvvareSpacing.sm),
                          Text(
                            result.sampleState.explanation,
                            style: AvvareTextStyles.body,
                          ),
                          const SizedBox(height: AvvareSpacing.lg),
                          Container(
                            width: 48,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AvvareColors.accentRule,
                              borderRadius:
                                  BorderRadius.circular(AvvareRadius.pill),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AvvareSpacing.xl),
                    Text(
                      'Suggested next steps',
                      style: AvvareTextStyles.bodyStrong,
                    ),
                    const SizedBox(height: AvvareSpacing.md),
                    for (final step in result.sampleState.nextSteps) ...[
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: AvvareSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: AvvareColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: AvvareSpacing.md),
                            Expanded(
                              child: Text(
                                step,
                                style: AvvareTextStyles.caption.copyWith(
                                  color: AvvareColors.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AvvareSpacing.sm),
                    const AvvareDisclaimerCard(),
                    const SizedBox(height: AvvareSpacing.xl),
                    AvvarePrimaryButton(
                      label: 'View history',
                      onPressed: () => context.go(AvvareRoutes.history),
                    ),
                    const SizedBox(height: AvvareSpacing.md),
                    AvvareSecondaryButton(
                      label: 'Back to Home',
                      onPressed: () => context.go(AvvareRoutes.home),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
