import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/avvare_icons.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';

/// Screen 1: Welcome — vertical stack on phones, 3-column "How it works" grid
/// on laptops/tablets (matching raktika.com's layout rhythm).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = AvvareBreakpoints.isDesktop(context);

    const step1 = AvvareStepCard(
      stepNumber: '01',
      icon: AvvareLucideIcon.droplets(),
      title: 'Take the Test',
      description: 'A non-invasive urine test done privately at home.',
      surfaceColor: AvvareColors.surfaceRose,
      iconTileColor: AvvareColors.iconRose,
    );
    const step2 = AvvareStepCard(
      stepNumber: '02',
      icon: AvvareLucideIcon.scanLine(),
      title: 'Get Results',
      description: 'Scan the test strip with your smartphone.',
      surfaceColor: AvvareColors.surfaceCream,
      iconTileColor: AvvareColors.iconCream,
    );
    const step3 = AvvareStepCard(
      stepNumber: '03',
      icon: AvvareLucideIcon.sparkles(),
      title: 'Understand',
      description:
          'Clear, actionable insights about hormonal health and next steps.',
      surfaceColor: AvvareColors.surfacePink,
      iconTileColor: AvvareColors.iconPink,
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: AvvarePageContainer(
            maxWidth: isDesktop ? 1080 : 560,
            padding: EdgeInsets.symmetric(
              horizontal: AvvareSpacing.screenPadding,
              vertical: isDesktop ? AvvareSpacing.xxxl : AvvareSpacing.screenPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: isDesktop ? Alignment.center : Alignment.centerLeft,
                  child: const AvvareConceptBadge(),
                ),
                const SizedBox(height: AvvareSpacing.lg),
                const AvvareSectionHeader(
                  eyebrow: 'Meet Avvare',
                  title: AvvareConstants.appName,
                  subtitle:
                      'Private at-home urine testing for PCOS and perimenopause clarity.',
                ),
                SizedBox(
                  height: isDesktop ? AvvareSpacing.xxxl : AvvareSpacing.xxl,
                ),
                if (isDesktop)
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: step1),
                        SizedBox(width: AvvareSpacing.cardGap),
                        Expanded(child: step2),
                        SizedBox(width: AvvareSpacing.cardGap),
                        Expanded(child: step3),
                      ],
                    ),
                  )
                else ...[
                  step1,
                  const SizedBox(height: AvvareSpacing.cardGap),
                  step2,
                  const SizedBox(height: AvvareSpacing.cardGap),
                  step3,
                ],
                SizedBox(
                  height: isDesktop ? AvvareSpacing.xxxl : AvvareSpacing.xxl,
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 360 : double.infinity,
                    ),
                    child: AvvarePrimaryButton(
                      label: 'Get started',
                      onPressed: () =>
                          context.push('${AvvareRoutes.auth}?mode=signup'),
                    ),
                  ),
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
            ),
          ),
        ),
      ),
    );
  }
}
