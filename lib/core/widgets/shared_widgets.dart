import 'package:flutter/material.dart';

import '../constants.dart';
import '../theme.dart';

/// Pill label marking this app as a concept demo (Welcome & Profile screens).
class AvvareConceptBadge extends StatelessWidget {
  const AvvareConceptBadge({super.key, this.label = AvvareConstants.conceptBadge});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AvvareSpacing.md,
        vertical: AvvareSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: AvvareColors.badge,
        borderRadius: BorderRadius.circular(AvvareRadius.pill),
      ),
      child: Text(
        label,
        style: AvvareTextStyles.badge,
      ),
    );
  }
}

/// Section header from `design.md`: eyebrow, serif title, centred secondary text.
class AvvareSectionHeader extends StatelessWidget {
  const AvvareSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.centered = true,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          eyebrow.toUpperCase(),
          textAlign: textAlign,
          style: AvvareTextStyles.eyebrow,
        ),
        const SizedBox(height: AvvareSpacing.sm),
        Text(
          title,
          textAlign: textAlign,
          style: AvvareTextStyles.display,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AvvareSpacing.sm),
          Text(
            subtitle!,
            textAlign: textAlign,
            style: AvvareTextStyles.body,
          ),
        ],
      ],
    );
  }
}

/// Soft card container: 20px radius, 1px white border, soft 4% shadow.
class AvvareCard extends StatelessWidget {
  const AvvareCard({
    super.key,
    required this.child,
    this.color = AvvareColors.surface,
    this.borderColor = AvvareColors.surface,
    this.padding = const EdgeInsets.all(AvvareSpacing.xl),
    this.onTap,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AvvareRadius.card),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: AvvareShadows.card,
      ),
      child: child,
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AvvareRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AvvareRadius.card),
        child: content,
      ),
    );
  }
}

/// Step card from `design.md`: number circle (01), icon tile, serif title,
/// centred description, 48x3 accent rule at bottom.
class AvvareStepCard extends StatelessWidget {
  const AvvareStepCard({
    super.key,
    required this.stepNumber,
    required this.icon,
    required this.title,
    required this.description,
    required this.surfaceColor,
    required this.iconTileColor,
  });

  final String stepNumber;
  final Widget icon;
  final String title;
  final String description;
  final Color surfaceColor;
  final Color iconTileColor;

  @override
  Widget build(BuildContext context) {
    return AvvareCard(
      color: surfaceColor,
      borderColor: AvvareColors.surface,
      padding: const EdgeInsets.all(AvvareSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AvvareColors.badge,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      stepNumber,
                      style: AvvareTextStyles.badge,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconTileColor,
                      borderRadius: BorderRadius.circular(AvvareRadius.iconTile),
                    ),
                    child: icon,
                  ),
                  const Spacer(),
                  const SizedBox(width: 32),
                ],
              ),
              const SizedBox(height: AvvareSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AvvareTextStyles.cardTitle,
              ),
              const SizedBox(height: AvvareSpacing.xs),
              Text(
                description,
                textAlign: TextAlign.center,
                style: AvvareTextStyles.caption,
              ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AvvareSpacing.lg),
              Container(
                width: 48,
                height: 3,
                decoration: BoxDecoration(
                  color: AvvareColors.accentRule,
                  borderRadius: BorderRadius.circular(AvvareRadius.pill),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Primary button: primary fill, white text, height >= 52px.
class AvvarePrimaryButton extends StatelessWidget {
  const AvvarePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AvvareSpacing.buttonHeight,
        minWidth: double.infinity,
      ),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AvvareSpacing.xl,
            vertical: AvvareSpacing.md,
          ),
          backgroundColor: AvvareColors.primary,
          foregroundColor: AvvareColors.onPrimary,
          disabledBackgroundColor: AvvareColors.surfaceDisabled,
          disabledForegroundColor: AvvareColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AvvareRadius.control),
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return AvvareColors.primaryPressed;
            }
            return null;
          }),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AvvareColors.onPrimary,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: AvvareSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AvvareTextStyles.button.copyWith(
                        color: enabled
                            ? AvvareColors.onPrimary
                            : AvvareColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Secondary button: transparent, 1px primary border, primary text, height >= 52px.
class AvvareSecondaryButton extends StatelessWidget {
  const AvvareSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.borderColor = AvvareColors.primary,
    this.textColor = AvvareColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AvvareSpacing.buttonHeight,
        minWidth: double.infinity,
      ),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(
            horizontal: AvvareSpacing.xl,
            vertical: AvvareSpacing.md,
          ),
          side: BorderSide(
            color: onPressed == null ? AvvareColors.border : borderColor,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AvvareRadius.control),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: AvvareSpacing.sm),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AvvareTextStyles.button.copyWith(
                  color: onPressed == null
                      ? AvvareColors.textSecondary
                      : textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round 48x48 back icon button matching Stitch headers.
class AvvareBackButton extends StatelessWidget {
  const AvvareBackButton({super.key, required this.onPressed, this.tooltip = 'Back'});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AvvareSpacing.minTapTarget,
      height: AvvareSpacing.minTapTarget,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: const Icon(Icons.arrow_back_rounded, color: AvvareColors.text),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AvvareSpacing.minTapTarget),
        ),
      ),
    );
  }
}

/// Input field with label, hint, white fill, 1px border, primary focus border.
/// Shows inline error messages with an icon (not color alone).
class AvvareTextField extends StatelessWidget {
  const AvvareTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.autofillHints,
    this.suffixIcon,
    this.trailingLabel,
    this.errorText,
    this.validator,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final Widget? suffixIcon;
  final Widget? trailingLabel;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: AvvareTextStyles.label),
            ),
            ?trailingLabel,
          ],
        ),
        const SizedBox(height: AvvareSpacing.sm),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          autofillHints: autofillHints,
          validator: validator,
          onChanged: onChanged,
          style: AvvareTextStyles.body.copyWith(color: AvvareColors.text),
          decoration: InputDecoration(
            hintText: hintText,
            suffixIcon: suffixIcon,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}

/// Error banner that always pairs an icon with readable text (not color alone).
class AvvareErrorBanner extends StatelessWidget {
  const AvvareErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AvvareSpacing.lg),
      decoration: BoxDecoration(
        color: AvvareColors.surfaceRose,
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        border: Border.all(color: AvvareColors.primary, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AvvareColors.primary,
            size: 20,
          ),
          const SizedBox(width: AvvareSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AvvareTextStyles.caption.copyWith(
                color: AvvareColors.text,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner marking sample/simulated results.
class AvvareSampleBanner extends StatelessWidget {
  const AvvareSampleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AvvareSpacing.lg,
        vertical: AvvareSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AvvareColors.surfaceCream,
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        border: Border.all(color: AvvareColors.accentRule, width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AvvareColors.primary,
            size: 20,
          ),
          const SizedBox(width: AvvareSpacing.sm),
          Expanded(
            child: Text(
              AvvareConstants.sampleResultLabel,
              style: AvvareTextStyles.label.copyWith(
                color: AvvareColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mandatory disclaimer box shown on every result screen.
class AvvareDisclaimerCard extends StatelessWidget {
  const AvvareDisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AvvareSpacing.lg),
      decoration: BoxDecoration(
        color: AvvareColors.surface,
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        border: Border.all(color: AvvareColors.border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.medical_information_outlined,
            color: AvvareColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AvvareSpacing.md),
          Expanded(
            child: Text(
              AvvareConstants.notADiagnosisText,
              style: AvvareTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard loading view used across async screens.
class AvvareLoadingView extends StatelessWidget {
  const AvvareLoadingView({super.key, this.message = 'Loading...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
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
              message,
              textAlign: TextAlign.center,
              style: AvvareTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}

/// Standard empty state view matching Avvare style.
class AvvareEmptyView extends StatelessWidget {
  const AvvareEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AvvareCard(
      color: AvvareColors.surfaceRose,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AvvareColors.iconRose,
              borderRadius: BorderRadius.circular(AvvareRadius.iconTile),
            ),
            child: Icon(icon, color: AvvareColors.primary, size: 24),
          ),
          const SizedBox(height: AvvareSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AvvareTextStyles.cardTitle,
          ),
          const SizedBox(height: AvvareSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AvvareTextStyles.caption,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AvvareSpacing.lg),
            AvvarePrimaryButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Standard error state view with icon, message, and retry option.
class AvvareErrorView extends StatelessWidget {
  const AvvareErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AvvareSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AvvareErrorBanner(message: message),
          if (onRetry != null) ...[
            const SizedBox(height: AvvareSpacing.lg),
            AvvareSecondaryButton(label: 'Try again', onPressed: onRetry),
          ],
        ],
      ),
    );
  }
}
