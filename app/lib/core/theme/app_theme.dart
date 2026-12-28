import 'package:material_ui/material_ui.dart';

/// Brand colours and the Material 3 light theme (prototype is light only).
/// "Pitch green on cream", taken from the Dugout web app's palette.
class AppColors {
  /// Main actions and highlights.
  static const primary = Color(0xFF135C30);

  /// App bar.
  static const header = Color(0xFF0B2E1A);

  /// Warnings, money owed and destructive actions.
  static const red = Color(0xFFC9302D);
  static const green = Color(0xFF298646);
  static const blue = Color(0xFF253A6C);
  static const amber = Color(0xFFE1A035);
  static const grey = Color(0xFF8A9088);

  static const ink = Color(0xFF0C1F13);
  static const inkMuted = Color(0xFF526355);
  static const background = Color(0xFFFAF5EB);
  static const card = Color(0xFFFEFDF8);
  static const border = Color(0xFFDFD9CB);

  /// Sand: selected chips and the navigation indicator.
  static const sand = Color(0xFFF1E5CC);
  static const onSand = Color(0xFF3E290F);
  static const greenSoft = Color(0xFFD1F2D7);
}

class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.red,
      onSecondary: Colors.white,
      tertiary: AppColors.green,
      onTertiary: Colors.white,
      error: AppColors.red,
      primaryContainer: AppColors.greenSoft,
      onPrimaryContainer: AppColors.header,
      secondaryContainer: AppColors.sand,
      onSecondaryContainer: AppColors.onSand,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceContainerLowest: AppColors.card,
      surfaceContainerLow: AppColors.card,
      surfaceContainer: AppColors.background,
      surfaceContainerHigh: AppColors.background,
      surfaceContainerHighest: AppColors.sand,
      outlineVariant: AppColors.border,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.header,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.card,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: const BorderSide(color: AppColors.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.sand,
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
