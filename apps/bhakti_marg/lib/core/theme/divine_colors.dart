import 'package:material_ui/material_ui.dart';

/// Extra theme tokens that Material's [ColorScheme] has no slot for.
@immutable
class DivineColors extends ThemeExtension<DivineColors> {
  const DivineColors({
    required this.gradientTop,
    required this.gradientBottom,
    required this.glow,
    required this.gold,
    required this.card,
    required this.cardBorder,
  });

  final Color gradientTop;
  final Color gradientBottom;
  final Color glow;
  final Color gold;
  final Color card;
  final Color cardBorder;

  LinearGradient get backgroundGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gradientTop, gradientBottom],
      );

  @override
  DivineColors copyWith({
    Color? gradientTop,
    Color? gradientBottom,
    Color? glow,
    Color? gold,
    Color? card,
    Color? cardBorder,
  }) =>
      DivineColors(
        gradientTop: gradientTop ?? this.gradientTop,
        gradientBottom: gradientBottom ?? this.gradientBottom,
        glow: glow ?? this.glow,
        gold: gold ?? this.gold,
        card: card ?? this.card,
        cardBorder: cardBorder ?? this.cardBorder,
      );

  @override
  DivineColors lerp(ThemeExtension<DivineColors>? other, double t) {
    if (other is! DivineColors) return this;
    return DivineColors(
      gradientTop: Color.lerp(gradientTop, other.gradientTop, t)!,
      gradientBottom: Color.lerp(gradientBottom, other.gradientBottom, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
}

extension DivineThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  DivineColors get divine => Theme.of(this).extension<DivineColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
