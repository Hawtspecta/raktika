import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../results/providers/results_providers.dart';

/// Screen 8: History — past simulated tests, newest first, matching Stitch layout.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyStreamProvider);

    return Scaffold(
      body: SafeArea(
        child: historyAsync.when(
          loading: () => const AvvareLoadingView(
            message: 'Loading your past demo tests...',
          ),
          error: (err, _) => AvvareErrorView(
            message: 'Could not load your test history. Please try again.',
            onRetry: () => ref.invalidate(historyStreamProvider),
          ),
          data: (items) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AvvareSpacing.screenPadding,
                AvvareSpacing.xxl,
                AvvareSpacing.screenPadding,
                AvvareSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('History', style: AvvareTextStyles.display),
                  const SizedBox(height: AvvareSpacing.xs),
                  Text(
                    'Past sample tests, newest first.',
                    style: AvvareTextStyles.body,
                  ),
                  const SizedBox(height: AvvareSpacing.md),
                  const AvvareSampleBanner(),
                  const SizedBox(height: AvvareSpacing.xl),
                  if (items.isEmpty)
                    AvvareEmptyView(
                      icon: Icons.history_rounded,
                      title: 'No past tests yet',
                      message:
                          'Completed demo tests will appear here, sorted newest first.',
                      actionLabel: 'Start a test',
                      onAction: () =>
                          context.push(AvvareRoutes.testInstructions),
                    )
                  else ...[
                    for (final item in items) ...[
                      AvvareCard(
                        color: AvvareColors.surface,
                        borderColor: AvvareColors.border,
                        onTap: () {
                          ref
                              .read(activeResultProvider.notifier)
                              .setResult(item);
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
                                    DateFormat('d MMM yyyy')
                                        .format(item.createdAt),
                                    style: AvvareTextStyles.bodyStrong,
                                  ),
                                ),
                                const SizedBox(width: AvvareSpacing.sm),
                                AvvareConceptBadge(
                                  label: item.sampleState.label,
                                ),
                              ],
                            ),
                            const SizedBox(height: AvvareSpacing.sm),
                            Text(
                              item.sampleState.summary,
                              style: AvvareTextStyles.caption,
                            ),
                            const SizedBox(height: AvvareSpacing.xs),
                            Text(
                              AvvareConstants.sampleResultLabel,
                              style: AvvareTextStyles.caption.copyWith(
                                fontSize: 12,
                                color: AvvareColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AvvareSpacing.cardGap),
                    ],
                    const SizedBox(height: AvvareSpacing.sm),
                    const AvvareDisclaimerCard(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
