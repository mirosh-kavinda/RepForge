import 'package:flutter/material.dart';

import 'rf_scales.dart';
import 'rf_tokens.dart';
import 'rf_typography.dart';

Color rfPressed(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - 0.08).clamp(0.0, 1.0)).toColor();
}

OutlineInputBorder _field(Color color, [double width = RfStroke.thin]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(RfRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );

ThemeData rfTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? RfColors.dark : RfColors.light;
  final t = RfTextStyles.standard;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.actionFill,
    onPrimary: c.onSolid,
    primaryContainer: c.actionTint,
    onPrimaryContainer: c.actionOnTint,
    secondary: c.successFill,
    onSecondary: c.onSolid,
    secondaryContainer: c.successTint,
    onSecondaryContainer: c.successOnTint,
    tertiary: c.restFill,
    onTertiary: c.onSolid,
    error: c.missedFill,
    onError: c.onSolid,
    errorContainer: c.missedTint,
    onErrorContainer: c.missedOnTint,
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    // Stock switches draw their off state in outline; border is under 3:1 (UI-06 AC1).
    outline: c.textMuted,
    outlineVariant: c.divider,
  );

  // Every slot is set so stock Material widgets also get the wght axis.
  final textTheme = TextTheme(
    displayLarge: t.statXl,
    displayMedium: t.statXl,
    displaySmall: t.statXl,
    headlineLarge: t.title,
    headlineMedium: t.title,
    headlineSmall: t.heading,
    titleLarge: t.heading,
    titleMedium: t.button,
    titleSmall: t.labelStrong,
    labelLarge: t.button,
    labelMedium: t.labelStrong,
    labelSmall: t.overline,
    bodyLarge: t.body,
    bodyMedium: t.body,
    bodySmall: t.label,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    dividerColor: c.divider,
    fontFamily: RfFonts.text,
    textTheme: textTheme,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: t.heading.copyWith(color: c.textPrimary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.navBar,
      indicatorColor: c.actionTint,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? c.actionOnTint
              : c.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => t.labelStrong.copyWith(
          color: s.contains(WidgetState.selected)
              ? c.textPrimary
              : c.textSecondary,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.navBar,
      indicatorColor: c.actionTint,
      selectedIconTheme: IconThemeData(color: c.actionOnTint),
      unselectedIconTheme: IconThemeData(color: c.textSecondary),
      selectedLabelTextStyle: t.labelStrong.copyWith(color: c.textPrimary),
      unselectedLabelTextStyle: t.labelStrong.copyWith(color: c.textSecondary),
    ),
    // The default, Ember itself, is under AA on light surfaces (UI-01 AC10).
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.actionInk,
        minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
      ),
    ),
    // primary (action fill) is under 3:1 on light surfaces (UI-06 AC2).
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.selected) &&
                !s.contains(WidgetState.disabled)
            ? c.actionInk
            : null,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.actionInk,
      linearTrackColor: c.divider,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surface,
      labelStyle: t.body.copyWith(color: c.textSecondary),
      hintStyle: t.body.copyWith(color: c.textMuted),
      border: _field(c.textMuted),
      enabledBorder: _field(c.textMuted),
      focusedBorder: _field(c.actionInk, RfStroke.thick),
      errorBorder: _field(c.missedInk),
      focusedErrorBorder: _field(c.missedInk, RfStroke.thick),
    ),
    extensions: [c, t],
  );
}
