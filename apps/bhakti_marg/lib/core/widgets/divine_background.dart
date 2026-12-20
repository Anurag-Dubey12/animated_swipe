import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/divine_colors.dart';

/// Soft gradient with a slowly turning mandala and drifting embers.
/// Minimal by design: low contrast so content always stays readable.
class DivineBackground extends StatefulWidget {
  const DivineBackground({super.key, required this.child, this.showMandala = true, this.particles = true});
  final Widget child;
  final bool showMandala;
  final bool particles;

  @override
  State<DivineBackground> createState() => _DivineBackgroundState();
}

class _DivineBackgroundState extends State<DivineBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = context.divine;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: d.backgroundGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.showMandala || widget.particles)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => CustomPaint(
                      painter: _BackgroundPainter(
                        t: reduce ? 0 : _c.value,
                        color: context.colors.primary,
                        glow: d.glow,
                        mandala: widget.showMandala,
                        particles: widget.particles && !reduce,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({required this.t, required this.color, required this.glow, required this.mandala, required this.particles});
  final double t;
  final Color color;
  final Color glow;
  final bool mandala;
  final bool particles;

  @override
  void paint(Canvas canvas, Size size) {
    if (mandala) {
      final c = Offset(size.width * 0.85, size.height * 0.08);
      MandalaPainter.paintMandala(canvas, c, size.width * 0.55, color.withValues(alpha: 0.06), t * 2 * math.pi);
    }
    if (particles) {
      final rnd = math.Random(11);
      final p = Paint();
      for (var i = 0; i < 18; i++) {
        final x = rnd.nextDouble() * size.width;
        final speed = 0.3 + rnd.nextDouble() * 0.7;
        final y = size.height - ((t * speed * 3 + rnd.nextDouble()) % 1.0) * size.height;
        final r = 1.2 + rnd.nextDouble() * 2.2;
        final fade = math.sin(((size.height - y) / size.height) * math.pi);
        p.color = glow.withValues(alpha: 0.35 * fade);
        canvas.drawCircle(Offset(x + math.sin(t * 20 + i) * 8, y), r, p);
      }
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.t != t || old.color != color;
}

/// Reusable mandala drawing used by backgrounds, splash and the jaap counter.
class MandalaPainter extends CustomPainter {
  MandalaPainter({required this.color, this.rotation = 0});
  final Color color;
  final double rotation;

  static void paintMandala(Canvas canvas, Offset center, double radius, Color color, double rotation) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    for (final ring in [0.35, 0.6, 0.85, 1.0]) {
      canvas.drawCircle(Offset.zero, radius * ring, stroke);
    }
    const petals = 16;
    for (var i = 0; i < petals; i++) {
      canvas.save();
      canvas.rotate(i * 2 * math.pi / petals);
      final path = Path()
        ..moveTo(0, -radius * 0.35)
        ..quadraticBezierTo(radius * 0.12, -radius * 0.6, 0, -radius * 0.85)
        ..quadraticBezierTo(-radius * 0.12, -radius * 0.6, 0, -radius * 0.35);
      canvas.drawPath(path, stroke);
      canvas.drawCircle(Offset(0, -radius * 0.93), radius * 0.03, stroke);
      canvas.restore();
    }
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 4 + math.pi / 8);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(radius * 0.1, -radius * 0.18, 0, -radius * 0.33)
        ..quadraticBezierTo(-radius * 0.1, -radius * 0.18, 0, 0);
      canvas.drawPath(path, stroke);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) =>
      paintMandala(canvas, size.center(Offset.zero), size.shortestSide / 2, color, rotation);

  @override
  bool shouldRepaint(MandalaPainter old) => old.rotation != rotation || old.color != color;
}
