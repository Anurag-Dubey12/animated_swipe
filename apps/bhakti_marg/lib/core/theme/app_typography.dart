import 'package:material_ui/material_ui.dart';

/// Typography from fonts bundled in assets/fonts (SIL Open Font License), so
/// every script renders beautifully offline with no runtime font download.
abstract final class AppTypography {
  static const ui = 'Poppins';
  static const brand = 'YatraOne';
  static const devanagariFamily = 'TiroDevanagariHindi';

  /// Indic faces tried, in order, for any glyph Poppins lacks, so localized
  /// UI text in every supported language uses a matching bundled font.
  static const fallback = <String>[
    devanagariFamily,
    'NotoSansGurmukhi',
    'NotoSansGujarati',
    'NotoSansBengali',
    'NotoSansOriya',
    'NotoSansTamil',
    'NotoSansTelugu',
    'NotoSansKannada',
    'NotoSansMalayalam',
  ];

  static TextTheme textTheme(TextTheme base) {
    final t = base.apply(fontFamily: ui, fontFamilyFallback: fallback);
    TextStyle? brandStyle(TextStyle? s) => s?.copyWith(fontFamily: brand, fontFamilyFallback: fallback);
    return t.copyWith(displaySmall: brandStyle(t.displaySmall), headlineMedium: brandStyle(t.headlineMedium));
  }

  /// Devanagari text for mantras, aartis and shlokas.
  static TextStyle devanagari({double size = 18, Color? color, FontWeight? weight, double height = 1.7}) => TextStyle(
        fontFamily: devanagariFamily,
        fontFamilyFallback: fallback,
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
      );

  /// Picks the face for the script [text] is written in (Devanagari,
  /// Gurmukhi, Tamil…), defaulting to the UI face for Latin text.
  static TextStyle script(String text, {double size = 18, Color? color, FontWeight? weight, double height = 1.5}) {
    TextStyle f(String family) =>
        TextStyle(fontFamily: family, fontFamilyFallback: fallback, fontSize: size, color: color, fontWeight: weight, height: height);
    for (final r in text.runes) {
      if (r < 0x0900) continue;
      if (r <= 0x097F) return devanagari(size: size, color: color, weight: weight, height: height);
      if (r <= 0x09FF) return f('NotoSansBengali');
      if (r <= 0x0A7F) return f('NotoSansGurmukhi');
      if (r <= 0x0AFF) return f('NotoSansGujarati');
      if (r <= 0x0B7F) return f('NotoSansOriya');
      if (r <= 0x0BFF) return f('NotoSansTamil');
      if (r <= 0x0C7F) return f('NotoSansTelugu');
      if (r <= 0x0CFF) return f('NotoSansKannada');
      if (r <= 0x0D7F) return f('NotoSansMalayalam');
      break;
    }
    return f(ui);
  }

  /// Decorative display face for headings and brand.
  static TextStyle display({double size = 28, Color? color}) =>
      TextStyle(fontFamily: brand, fontFamilyFallback: fallback, fontSize: size, color: color, height: 1.2);
}
