import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'core/widgets/avvare_icons.dart';
import 'core/widgets/shared_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AvvareApp());
}

class AvvareApp extends StatelessWidget {
  const AvvareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AvvareConstants.appName} — ${AvvareConstants.conceptBadge}',
      debugShowCheckedModeBanner: false,
      theme: buildAvvareTheme(),
      home: const _ThemePreviewScreen(),
    );
  }
}

/// Temporary Step 1 shell verifying design.md tokens and shared widgets.
/// Replaced by GoRouter + full Welcome/Auth/Consent/App flows in Step 3.
class _ThemePreviewScreen extends StatelessWidget {
  const _ThemePreviewScreen();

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
                title: 'Avvare',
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
                    'Clear, plain-language insights and next steps.',
                surfaceColor: AvvareColors.surfacePink,
                iconTileColor: AvvareColors.iconPink,
              ),
              const SizedBox(height: AvvareSpacing.xxl),
              AvvarePrimaryButton(
                label: 'Get started',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
