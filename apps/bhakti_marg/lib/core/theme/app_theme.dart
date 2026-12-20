import 'package:material_ui/material_ui.dart';

import 'app_typography.dart';
import 'divine_colors.dart';
import 'divine_palette.dart';

/// Builds a minimal, warm Material 3 theme from a [DivinePalette].
abstract final class AppTheme {
  static ThemeData build(DivinePalette palette, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
      primary: dark ? Color.lerp(palette.primary, Colors.white, 0.25) : palette.primary,
      secondary: palette.secondary,
      surface: dark ? const Color(0xFF15100D) : const Color(0xFFFFFBF5),
    );
    final divine = DivineColors(
      gradientTop: dark
          ? Color.lerp(const Color(0xFF15100D), palette.primary, 0.18)!
          : Color.lerp(const Color(0xFFFFFBF5), palette.glow, 0.35)!,
      gradientBottom: dark ? const Color(0xFF0E0A08) : const Color(0xFFFFFBF5),
      glow: palette.glow,
      gold: const Color(0xFFD4A62A),
      card: dark ? const Color(0xFF221A15) : Colors.white,
      cardBorder: dark
          ? Colors.white.withValues(alpha: 0.06)
          : palette.primary.withValues(alpha: 0.10),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
    final text = AppTypography.textTheme(base.textTheme);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: [divine],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: divine.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: divine.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: divine.cardBorder),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: divine.card,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: divine.card,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: divine.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: divine.cardBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: divine.cardBorder)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      }),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
