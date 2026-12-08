import 'package:material_ui/material_ui.dart';

/// mElon mockup tokens — teal brand, mint surface, amber accent.
class MelonColors {
  static const brand = Color(0xFF0F766E);
  static const brandDark = Color(0xFF115E59);
  static const accent = Color(0xFFF59E0B);
  static const bg = Color(0xFFF0FDFA);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF134E4A);
  static const muted = Color(0xFF5B7C79);
  static const border = Color(0xFFCCFBF1);
  static const danger = Color(0xFFDC2626);
  static const ok = Color(0xFF16A34A);

  static const science = Color(0xFF4ADE80);
  static const technology = Color(0xFF38BDF8);
  static const engineering = Color(0xFFFB923C);
  static const mathematics = Color(0xFF2DD4BF);
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MelonColors.brand,
      primary: MelonColors.brand,
      secondary: MelonColors.accent,
      surface: MelonColors.surface,
      error: MelonColors.danger,
      brightness: Brightness.light,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MelonColors.bg,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: MelonColors.ink,
        displayColor: MelonColors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MelonColors.bg,
        foregroundColor: MelonColors.brandDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: MelonColors.brandDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: MelonColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: MelonColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: MelonColors.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MelonColors.brandDark,
          minimumSize: const Size(48, 52),
          side: const BorderSide(color: MelonColors.border, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MelonColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MelonColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MelonColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MelonColors.brand, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: MelonColors.surface,
        indicatorColor: const Color(0xFFCCFBF1),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 28,
            color: selected ? MelonColors.brand : MelonColors.muted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return base.textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? MelonColors.brand : MelonColors.muted,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: MelonColors.brand,
        selectedIconTheme: const IconThemeData(color: Colors.white),
        unselectedIconTheme: IconThemeData(color: Colors.white.withValues(alpha: 0.7)),
        selectedLabelTextStyle: base.textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: base.textTheme.labelMedium?.copyWith(
          color: Colors.white.withValues(alpha: 0.75),
        ),
        indicatorColor: MelonColors.brandDark,
      ),
    );
  }

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600;
}
