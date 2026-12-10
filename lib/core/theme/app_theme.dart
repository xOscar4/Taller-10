import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tema oscuro de la app con la paleta de [AppColors].
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    const ColorScheme scheme = ColorScheme.dark(
      primary: AppColors.cyan,
      onPrimary: AppColors.night,
      secondary: AppColors.silver,
      onSecondary: AppColors.night,
      surface: AppColors.navy,
      onSurface: AppColors.white,
      primaryContainer: AppColors.royal,
      onPrimaryContainer: AppColors.white,
      surfaceContainerHighest: AppColors.navyLight,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.night,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.white,
        titleTextStyle: TextStyle(
          color: AppColors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.navy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.cyan,
        textColor: AppColors.white,
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.cyan),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cyan,
          foregroundColor: AppColors.night,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.navy,
        headerBackgroundColor: AppColors.royal,
        headerForegroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        todayBorder: const BorderSide(color: AppColors.cyan),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
