import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';
import '../theme/divine_colors.dart';
import 'divine_background.dart';

/// Breathing Om glyph inside a slowly rotating mandala halo.
class GlowOm extends StatefulWidget {
  const GlowOm({super.key, this.size = 180, this.glyph = 'ॐ'});
  final double size;
  final String glyph;

  @override
  State<GlowOm> createState() => _GlowOmState();
}

class _GlowOmState extends State<GlowOm> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    final glow = context.divine.glow;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final breath = 0.5 + 0.5 * math.sin(_c.value * 2 * math.pi);
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: widget.size * (0.7 + 0.08 * breath),
                height: widget.size * (0.7 + 0.08 * breath),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: glow.withValues(alpha: 0.35 + 0.25 * breath), blurRadius: 60, spreadRadius: 6)],
                ),
              ),
              CustomPaint(
                size: Size.square(widget.size),
                painter: MandalaPainter(color: primary.withValues(alpha: 0.35), rotation: _c.value * math.pi / 3),
              ),
              Text(
                widget.glyph,
                style: AppTypography.devanagari(size: widget.size * 0.38, color: primary, height: 1.1)
                    .copyWith(shadows: [Shadow(color: glow, blurRadius: 18 + 12 * breath)]),
              ),
            ],
          );
        },
      ),
    );
  }
}
