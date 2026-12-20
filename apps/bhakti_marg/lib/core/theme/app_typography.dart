import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) =>
      GoogleFonts.poppinsTextTheme(base).copyWith(
        displaySmall: GoogleFonts.yatraOne(textStyle: base.displaySmall),
        headlineMedium: GoogleFonts.yatraOne(textStyle: base.headlineMedium),
      );

  /// Devanagari text for mantras, aartis and shlokas.
  static TextStyle devanagari({double size = 18, Color? color, FontWeight? weight, double height = 1.7}) =>
      GoogleFonts.tiroDevanagariHindi(fontSize: size, color: color, fontWeight: weight, height: height);

  /// Decorative display face for headings and brand.
  static TextStyle display({double size = 28, Color? color}) =>
      GoogleFonts.yatraOne(fontSize: size, color: color, height: 1.2);
}
