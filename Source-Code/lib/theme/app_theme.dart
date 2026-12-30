import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';
import 'polarity_colors.dart';

export 'app_spacing.dart';
export 'polarity_colors.dart';

abstract final class AppTheme {
  static const Color primarySeed = Color(0xFF1D4E89);
  static const Color secondarySeed = Color(0xFFA8421E);
  static const Color tertiarySeed = Color(0xFF1B6B4D);

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colorScheme: _lightColorScheme,
        polarity: PolarityColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: _darkColorScheme,
        polarity: PolarityColors.dark,
      );

  static ThemeData get lightHighContrast => _buildTheme(
        brightness: Brightness.light,
        colorScheme: _lightColorScheme.copyWith(
          primary: const Color(0xFF0D3566),
          secondary: const Color(0xFF832D0F),
          onSurface: const Color(0xFF000000),
          onSurfaceVariant: const Color(0xFF2B3540),
          outline: const Color(0xFF3E4A59),
          outlineVariant: const Color(0xFF6B7888),
        ),
        polarity: PolarityColors.light.copyWith(
          wordAccent: const Color(0xFF0D3566),
          wordBorder: const Color(0xFF4D77A8),
          antonymAccent: const Color(0xFF832D0F),
          antonymBorder: const Color(0xFFBF6544),
        ),
        highContrast: true,
      );

  static ThemeData get darkHighContrast => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: _darkColorScheme.copyWith(
          primary: const Color(0xFFB5D8FF),
          secondary: const Color(0xFFFFCBB5),
          onSurface: const Color(0xFFFFFFFF),
          onSurfaceVariant: const Color(0xFFDCE4EE),
          outline: const Color(0xFF9EB0C4),
          outlineVariant: const Color(0xFF6F8094),
        ),
        polarity: PolarityColors.dark.copyWith(
          wordAccent: const Color(0xFFB5D8FF),
          wordBorder: const Color(0xFF7CB4F0),
          antonymAccent: const Color(0xFFFFCBB5),
          antonymBorder: const Color(0xFFFFA07D),
        ),
        highContrast: true,
      );

  static final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
    seedColor: primarySeed,
    brightness: Brightness.light,
  ).copyWith(
    primary: const Color(0xFF1D4E89),
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFFD8E6F8),
    onPrimaryContainer: const Color(0xFF0A2442),
    secondary: const Color(0xFFA8421E),
    onSecondary: const Color(0xFFFFFFFF),
    secondaryContainer: const Color(0xFFFBE5DC),
    onSecondaryContainer: const Color(0xFF471605),
    tertiary: const Color(0xFF1B6B4D),
    onTertiary: const Color(0xFFFFFFFF),
    tertiaryContainer: const Color(0xFFD5F0E4),
    onTertiaryContainer: const Color(0xFF093524),
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF141B24),
    onSurfaceVariant: const Color(0xFF4B5868),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFF7F8FA),
    surfaceContainer: const Color(0xFFF0F3F7),
    surfaceContainerHigh: const Color(0xFFE8EDF3),
    surfaceContainerHighest: const Color(0xFFDFE6EE),
    outline: const Color(0xFF748294),
    outlineVariant: const Color(0xFFD5DCE5),
    error: const Color(0xFFB3261E),
    onError: const Color(0xFFFFFFFF),
  );

  static final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
    seedColor: primarySeed,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFF8FC1F7),
    onPrimary: const Color(0xFF0A2544),
    primaryContainer: const Color(0xFF193758),
    onPrimaryContainer: const Color(0xFFDCEBFF),
    secondary: const Color(0xFFFFB091),
    onSecondary: const Color(0xFF4A1806),
    secondaryContainer: const Color(0xFF5A2715),
    onSecondaryContainer: const Color(0xFFFFE5D9),
    tertiary: const Color(0xFF7AD6AE),
    onTertiary: const Color(0xFF073422),
    tertiaryContainer: const Color(0xFF134532),
    onTertiaryContainer: const Color(0xFFD0F7E6),
    surface: const Color(0xFF151C24),
    onSurface: const Color(0xFFEBF0F5),
    onSurfaceVariant: const Color(0xFFAAB6C4),
    surfaceContainerLowest: const Color(0xFF0C1117),
    surfaceContainerLow: const Color(0xFF151C24),
    surfaceContainer: const Color(0xFF1B242E),
    surfaceContainerHigh: const Color(0xFF232E3B),
    surfaceContainerHighest: const Color(0xFF2C3947),
    outline: const Color(0xFF647486),
    outlineVariant: const Color(0xFF2D3846),
    error: const Color(0xFFFFB4AB),
    onError: const Color(0xFF690005),
  );

  static TextTheme _buildTextTheme(ColorScheme colors) {
    final base = colors.brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return base.copyWith(
      displaySmall: TextStyle(
        fontSize: 32,
        height: 1.15,
        letterSpacing: -0.6,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        height: 1.2,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.25,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.3,
        letterSpacing: -0.15,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        letterSpacing: 0.0,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.4,
        letterSpacing: 0.05,
        fontWeight: FontWeight.w600,
        color: colors.onSurfaceVariant,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w400,
        color: colors.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.5,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w400,
        color: colors.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: 1.45,
        letterSpacing: 0.15,
        fontWeight: FontWeight.w400,
        color: colors.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.2,
        letterSpacing: 0.15,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.2,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w700,
        color: colors.onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.2,
        letterSpacing: 0.45,
        fontWeight: FontWeight.w700,
        color: colors.onSurfaceVariant,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required PolarityColors polarity,
    bool highContrast = false,
  }) {
    final isDark = brightness == Brightness.dark;
    final scaffoldBackground = highContrast
        ? (isDark ? const Color(0xFF05080C) : const Color(0xFFFFFFFF))
        : (isDark ? const Color(0xFF0E141B) : const Color(0xFFF5F7FA));
    final textTheme = _buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      extensions: [polarity],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardLg,
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: highContrast ? 1.5 : 1,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium!.copyWith(
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardMd),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardMd),
          side: BorderSide(color: colorScheme.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardSm),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.full),
        padding: AppSpacing.chipPadding,
        labelStyle: textTheme.labelMedium?.copyWith(color: colorScheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.cardMd,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.cardMd,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.cardMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.cardMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardMd),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? colorScheme.surfaceContainerHighest : colorScheme.onSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? colorScheme.onSurface : colorScheme.surface,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardMd),
      ),
    );
  }
}
