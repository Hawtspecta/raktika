import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All design tokens from `design.md` (Avvare concept demo).
/// No hex color values should appear anywhere else in the app.
abstract final class AvvareColors {
  // Measured from raktika.com "How it works"
  static const Color primary = Color(0xFFB4000B);
  static const Color background = Color(0xFFF9F9F9);
  static const Color text = Color(0xFF1A1C1C);
  static const Color textSecondary = Color(0xFF5C5F60);
  static const Color surfaceRose = Color(0xFFFEF2F2);
  static const Color surfaceCream = Color(0xFFFFF7ED);
  static const Color surfacePink = Color(0xFFFFF1F2);
  static const Color iconRose = Color(0xFFFEE2E2);
  static const Color iconCream = Color(0xFFFFEDD5);
  static const Color iconPink = Color(0xFFFFE4E6);
  static const Color badge = Color(0xFFF6D8DA);
  static const Color accentRule = Color(0xFFF0C2C4);

  // Added for the app
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryPressed = Color(0xFF8F0009);
  static const Color border = Color(0xFFE5E7EB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDisabled = Color(0xFFEEF0F2);
  static const Color shadow = Color(0x0A000000); // black at 4%
  static const Color overlayScrim = Color(0x521A1C1C);
}

abstract final class AvvareSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double screenPadding = 24;
  static const double cardGap = 16;
  static const double minTapTarget = 48;
  static const double buttonHeight = 52;
}

abstract final class AvvareRadius {
  static const double card = 20;
  static const double iconTile = 14;
  static const double control = 12;
  static const double pill = 9999;
}

abstract final class AvvareShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: AvvareColors.shadow,
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}

abstract final class AvvareTextStyles {
  static TextStyle display = GoogleFonts.libreCaslonText(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w400,
    color: AvvareColors.text,
  );

  static TextStyle title = GoogleFonts.libreCaslonText(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w400,
    color: AvvareColors.text,
  );

  static TextStyle cardTitle = GoogleFonts.libreCaslonText(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w400,
    color: AvvareColors.text,
  );

  static TextStyle body = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    height: 26 / 16,
    fontWeight: FontWeight.w400,
    color: AvvareColors.textSecondary,
  );

  static TextStyle bodyStrong = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: AvvareColors.text,
  );

  static TextStyle caption = GoogleFonts.hankenGrotesk(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AvvareColors.textSecondary,
  );

  static TextStyle label = GoogleFonts.hankenGrotesk(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AvvareColors.text,
  );

  static TextStyle button = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w700,
    color: AvvareColors.onPrimary,
  );

  static TextStyle eyebrow = GoogleFonts.hankenGrotesk(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 3.0,
    color: AvvareColors.primary,
  );

  static TextStyle badge = GoogleFonts.hankenGrotesk(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    color: AvvareColors.primary,
  );

  static TextStyle timer = GoogleFonts.libreCaslonText(
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w400,
    color: AvvareColors.text,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData buildAvvareTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AvvareColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AvvareColors.primary,
    onPrimary: AvvareColors.onPrimary,
    primaryContainer: AvvareColors.surfaceRose,
    onPrimaryContainer: AvvareColors.text,
    secondary: AvvareColors.primaryPressed,
    onSecondary: AvvareColors.onPrimary,
    surface: AvvareColors.surface,
    onSurface: AvvareColors.text,
    onSurfaceVariant: AvvareColors.textSecondary,
    outline: AvvareColors.border,
    error: AvvareColors.primary,
    onError: AvvareColors.onPrimary,
    errorContainer: AvvareColors.surfaceRose,
    onErrorContainer: AvvareColors.text,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AvvareColors.background,
    textTheme: GoogleFonts.hankenGroteskTextTheme().copyWith(
      displayLarge: AvvareTextStyles.display,
      headlineMedium: AvvareTextStyles.title,
      titleLarge: AvvareTextStyles.cardTitle,
      titleMedium: AvvareTextStyles.bodyStrong,
      bodyLarge: AvvareTextStyles.body,
      bodyMedium: AvvareTextStyles.caption,
      labelLarge: AvvareTextStyles.button,
      labelMedium: AvvareTextStyles.label,
      labelSmall: AvvareTextStyles.eyebrow,
    ),
    dividerTheme: const DividerThemeData(
      color: AvvareColors.border,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AvvareColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AvvareSpacing.lg,
        vertical: 14,
      ),
      hintStyle: AvvareTextStyles.body.copyWith(
        color: AvvareColors.textSecondary,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        borderSide: const BorderSide(color: AvvareColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        borderSide: const BorderSide(color: AvvareColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        borderSide: const BorderSide(color: AvvareColors.primary, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        borderSide: const BorderSide(color: AvvareColors.primary, width: 1.5),
      ),
      errorStyle: AvvareTextStyles.caption.copyWith(
        color: AvvareColors.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AvvareColors.primary;
        }
        return AvvareColors.surface;
      }),
      checkColor: WidgetStateProperty.all(AvvareColors.onPrimary),
      side: const BorderSide(color: AvvareColors.textSecondary, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AvvareColors.surface,
      indicatorColor: AvvareColors.surfaceRose,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AvvareTextStyles.caption.copyWith(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AvvareColors.primary : AvvareColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AvvareColors.primary : AvvareColors.textSecondary,
          size: 22,
        );
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AvvareColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AvvareRadius.card),
      ),
    ),
  );
}
