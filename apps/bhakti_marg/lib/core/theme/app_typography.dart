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

  /// Picks a beautiful face for the script [text] is written in (Devanagari,
  /// Gurmukhi, Tamil…). Falls back to the system font when offline.
  static TextStyle script(String text, {double size = 18, Color? color, FontWeight? weight, double height = 1.5}) {
    TextStyle f(TextStyle Function({double? fontSize, Color? color, FontWeight? fontWeight, double? height}) font) =>
        font(fontSize: size, color: color, fontWeight: weight, height: height);
    for (final r in text.runes) {
      if (r < 0x0900) continue;
      if (r <= 0x097F) return devanagari(size: size, color: color, weight: weight, height: height);
      if (r <= 0x09FF) return f(GoogleFonts.notoSansBengali);
      if (r <= 0x0A7F) return f(GoogleFonts.notoSansGurmukhi);
      if (r <= 0x0AFF) return f(GoogleFonts.notoSansGujarati);
      if (r <= 0x0B7F) return f(GoogleFonts.notoSansOriya);
      if (r <= 0x0BFF) return f(GoogleFonts.notoSansTamil);
      if (r <= 0x0C7F) return f(GoogleFonts.notoSansTelugu);
      if (r <= 0x0CFF) return f(GoogleFonts.notoSansKannada);
      if (r <= 0x0D7F) return f(GoogleFonts.notoSansMalayalam);
      break;
    }
    return GoogleFonts.poppins(fontSize: size, color: color, fontWeight: weight, height: height);
  }

  /// Decorative display face for headings and brand.
  static TextStyle display({double size = 28, Color? color}) =>
      GoogleFonts.yatraOne(fontSize: size, color: color, height: 1.2);
}
