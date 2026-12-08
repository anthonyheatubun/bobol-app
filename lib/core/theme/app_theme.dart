import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  static const _subThemes = FlexSubThemesData(
    interactionEffects: true,
    tintedDisabledControls: true,
    blendOnLevel: 10,
    useM2StyleDividerInM3: true,
    inputDecoratorBorderType: FlexInputBorderType.outline,
    inputDecoratorRadius: 16,
    inputDecoratorFocusedBorderWidth: 1.5,
    cardRadius: 20,
    elevatedButtonRadius: 14,
    filledButtonRadius: 14,
    outlinedButtonRadius: 14,
    navigationBarSelectedLabelSize: 12,
    navigationBarUnselectedLabelSize: 12,
    navigationBarHeight: 72,
    navigationBarIndicatorRadius: 16,
    chipRadius: 12,
    dialogRadius: 24,
    bottomSheetRadius: 28,
    adaptiveRemoveElevationTint: FlexAdaptive.all(),
  );

  static ThemeData get light {
    final base = FlexThemeData.light(
      scheme: FlexScheme.sanJuanBlue,
      useMaterial3: true,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 4,
      subThemesData: _subThemes,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      swapLegacyOnMaterial3: true,
    );
    return _withTypography(base);
  }

  static ThemeData get dark {
    final base = FlexThemeData.dark(
      scheme: FlexScheme.sanJuanBlue,
      useMaterial3: true,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 18,
      subThemesData: _subThemes.copyWith(blendOnLevel: 20),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      swapLegacyOnMaterial3: true,
    );
    return _withTypography(base);
  }

  static ThemeData _withTypography(ThemeData theme) {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(theme.textTheme);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest;
    final border = scheme.outlineVariant.withValues(alpha: isDark ? 0.65 : 0.5);

    return theme.copyWith(
      textTheme: textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      primaryTextTheme: GoogleFonts.plusJakartaSansTextTheme(
        theme.primaryTextTheme,
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: theme.appBarTheme.copyWith(
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      cardTheme: theme.cardTheme.copyWith(
        elevation: 0,
        color: cardColor,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
      ),
      listTileTheme: theme.listTileTheme.copyWith(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        titleTextStyle: textTheme.titleSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        elevation: 0,
        backgroundColor: isDark ? scheme.surfaceContainer : scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
        ),
      ),
      dividerTheme: theme.dividerTheme.copyWith(
        color: border,
        thickness: 1,
      ),
    );
  }
}
