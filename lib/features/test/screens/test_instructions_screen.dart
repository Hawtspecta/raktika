import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/avvare_icons.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../data/test_instructions_data.dart';

/// Screen 5a: Test instructions — one step per page (`PageView`), matching Stitch.
class TestInstructionsScreen extends StatefulWidget {
  const TestInstructionsScreen({super.key});

  @override
  State<TestInstructionsScreen> createState() => _TestInstructionsScreenState();
}

class _TestInstructionsScreenState extends State<TestInstructionsScreen> {
  final _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AvvareRoutes.home);
    }
  }

  void _goNext() {
    if (_currentIndex < avvareTestInstructions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.push(AvvareRoutes.testTimer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = avvareTestInstructions.length;
    final progress = (_currentIndex + 1) / total;
    final isLast = _currentIndex == total - 1;
    final isDesktop = AvvareBreakpoints.isDesktop(context);

    return Scaffold(
      body: SafeArea(
        child: AvvarePageContainer(
          maxWidth: isDesktop ? 920 : 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AvvareBackButton(onPressed: _goBack),
                  Text(
                    'Step ${_currentIndex + 1} of $total',
                    style: AvvareTextStyles.label.copyWith(
                      color: AvvareColors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AvvareSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AvvareRadius.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AvvareColors.badge,
                  color: AvvareColors.primary,
                ),
              ),
              const SizedBox(height: AvvareSpacing.xl),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: total,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final step = avvareTestInstructions[index];
                    if (isDesktop) {
                      return Center(
                        child: SingleChildScrollView(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _StepIllustrationCard(step: step),
                              ),
                              const SizedBox(width: AvvareSpacing.xxxl),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      step.title,
                                      style: AvvareTextStyles.display,
                                    ),
                                    const SizedBox(height: AvvareSpacing.sm),
                                    Text(
                                      step.description,
                                      style: AvvareTextStyles.body,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StepIllustrationCard(step: step),
                          const SizedBox(height: AvvareSpacing.xl),
                          Text(
                            step.title,
                            style: AvvareTextStyles.display,
                          ),
                          const SizedBox(height: AvvareSpacing.sm),
                          Text(
                            step.description,
                            style: AvvareTextStyles.body,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AvvareSpacing.lg),
              Align(
                alignment: isDesktop ? Alignment.centerRight : Alignment.center,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 360 : double.infinity,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AvvareSecondaryButton(
                          label: 'Back',
                          onPressed: _goBack,
                        ),
                      ),
                      const SizedBox(width: AvvareSpacing.md),
                      Expanded(
                        child: AvvarePrimaryButton(
                          label: isLast ? 'Start timer' : 'Next',
                          onPressed: _goNext,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepIllustrationCard extends StatelessWidget {
  const _StepIllustrationCard({required this.step});

  final TestInstructionStep step;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (step.stepNumber) {
      1 => AvvareColors.surfaceRose,
      2 => AvvareColors.surfaceCream,
      3 => AvvareColors.surfacePink,
      _ => AvvareColors.surfaceRose,
    };
    final tileColor = switch (step.stepNumber) {
      1 => AvvareColors.iconRose,
      2 => AvvareColors.iconCream,
      3 => AvvareColors.iconPink,
      _ => AvvareColors.iconRose,
    };
    final icon = switch (step.illustration) {
      StepIllustrationKind.collect => const AvvareLucideIcon.droplets(size: 40),
      StepIllustrationKind.dip =>
        const Icon(Icons.straighten_rounded, size: 40, color: AvvareColors.primary),
      StepIllustrationKind.layFlat =>
        const Icon(Icons.horizontal_rule_rounded, size: 44, color: AvvareColors.primary),
      StepIllustrationKind.waitTimer =>
        const Icon(Icons.timer_outlined, size: 40, color: AvvareColors.primary),
    };

    return AvvareCard(
      color: bgColor,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadius.circular(AvvareRadius.card),
              ),
              child: icon,
            ),
            const SizedBox(height: AvvareSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AvvareSpacing.md,
                vertical: AvvareSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: AvvareColors.badge,
                borderRadius: BorderRadius.circular(AvvareRadius.pill),
              ),
              child: Text(
                '0${step.stepNumber}',
                style: AvvareTextStyles.badge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
