import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/avvare_icons.dart';
import '../../../core/widgets/shared_widgets.dart';

/// Screen 1: Welcome — rebuilt natively from Stitch layout with `design.md` tokens.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AvvareSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AvvareConceptBadge(),
              ),
              const SizedBox(height: AvvareSpacing.lg),
              const AvvareSectionHeader(
                eyebrow: 'Meet Avvare',
                title: AvvareConstants.appName,
                subtitle:
                    'Private at-home urine testing for PCOS and perimenopause clarity.',
              ),
              const SizedBox(height: AvvareSpacing.xxl),
              const AvvareStepCard(
                stepNumber: '01',
                icon: AvvareLucideIcon.droplets(),
                title: 'Take the Test',
                description:
                    'A non-invasive urine test done privately at home.',
                surfaceColor: AvvareColors.surfaceRose,
                iconTileColor: AvvareColors.iconRose,
              ),
              const SizedBox(height: AvvareSpacing.cardGap),
              const AvvareStepCard(
                stepNumber: '02',
                icon: AvvareLucideIcon.scanLine(),
                title: 'Get Results',
                description: 'Scan the test strip with your smartphone.',
                surfaceColor: AvvareColors.surfaceCream,
                iconTileColor: AvvareColors.iconCream,
              ),
              const SizedBox(height: AvvareSpacing.cardGap),
              const AvvareStepCard(
                stepNumber: '03',
                icon: AvvareLucideIcon.sparkles(),
                title: 'Understand',
                description:
                    'Clear, actionable insights about hormonal health and next steps.',
                surfaceColor: AvvareColors.surfacePink,
                iconTileColor: AvvareColors.iconPink,
              ),
              const SizedBox(height: AvvareSpacing.xxl),
              AvvarePrimaryButton(
                label: 'Get started',
                onPressed: () => context.push('${AvvareRoutes.auth}?mode=signup'),
              ),
              const SizedBox(height: AvvareSpacing.md),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: AvvareTextStyles.caption,
                    ),
                    TextButton(
                      onPressed: () =>
                          context.push('${AvvareRoutes.auth}?mode=login'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AvvareSpacing.minTapTarget,
                          AvvareSpacing.minTapTarget,
                        ),
                        foregroundColor: AvvareColors.primary,
                      ),
                      child: Text(
                        'Log in',
                        style: AvvareTextStyles.label.copyWith(
                          color: AvvareColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
