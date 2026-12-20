import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';

/// Shows a deity image when one is configured in the backend, otherwise an
/// original, generated emblem: the deity's sacred glyph on a haloed disc in
/// the deity's own colours. No copyrighted artwork is bundled.
class DeityAvatar extends StatelessWidget {
  const DeityAvatar({
    super.key,
    required this.symbol,
    required this.primary,
    required this.secondary,
    this.imageUrl = '',
    this.size = 72,
    this.heroTag,
  });

  final String symbol;
  final Color primary;
  final Color secondary;
  final String imageUrl;
  final double size;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final emblem = _Emblem(symbol: symbol, primary: primary, secondary: secondary, size: size);
    final Widget child = imageUrl.isEmpty
        ? emblem
        : ClipOval(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (_, _) => emblem,
              errorWidget: (_, _, _) => emblem,
            ),
          );
    return heroTag == null ? child : Hero(tag: heroTag!, child: child);
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.symbol, required this.primary, required this.secondary, required this.size});
  final String symbol;
  final Color primary;
  final Color secondary;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color.lerp(secondary, Colors.white, 0.35)!, secondary, primary],
          stops: const [0, 0.45, 1],
        ),
        boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.35), blurRadius: size * 0.25, spreadRadius: 1)],
        border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: size * 0.025),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: EdgeInsets.all(size * 0.14),
        child: FittedBox(
          child: Text(
            symbol,
            style: AppTypography.script(symbol, size: size * 0.42, color: Colors.white, weight: FontWeight.w600, height: 1.1)
                .copyWith(shadows: [Shadow(color: primary.withValues(alpha: 0.8), blurRadius: 6)]),
          ),
        ),
      ),
    );
  }
}
