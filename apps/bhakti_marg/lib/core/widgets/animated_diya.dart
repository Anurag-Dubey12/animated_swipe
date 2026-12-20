import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A hand-painted clay diya with a living, flickering flame.
class AnimatedDiya extends StatefulWidget {
  const AnimatedDiya({super.key, this.size = 64, this.lit = true});
  final double size;
  final bool lit;

  @override
  State<AnimatedDiya> createState() => _AnimatedDiyaState();
}

class _AnimatedDiyaState extends State<AnimatedDiya> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size(widget.size, widget.size * 1.15),
          painter: DiyaPainter(t: _c.value, lit: widget.lit),
        ),
      ),
    );
  }
}

class DiyaPainter extends CustomPainter {
  DiyaPainter({required this.t, required this.lit});
  final double t;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.78;
    final flicker = math.sin(t * 2 * math.pi * 3) * 0.06 + math.sin(t * 2 * math.pi * 7) * 0.03;

    if (lit) {
      final glowR = w * (0.75 + flicker);
      canvas.drawCircle(
        Offset(w / 2, h * 0.4),
        glowR,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFFFFC46B).withValues(alpha: 0.45),
            const Color(0xFFFFC46B).withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: Offset(w / 2, h * 0.4), radius: glowR)),
      );
    }

    // Clay bowl
    final bowl = Path()
      ..moveTo(w * 0.08, h * 0.6)
      ..quadraticBezierTo(w * 0.5, h * 0.7, w * 0.92, h * 0.6)
      ..quadraticBezierTo(w * 0.86, baseY + h * 0.12, w * 0.5, baseY + h * 0.12)
      ..quadraticBezierTo(w * 0.14, baseY + h * 0.12, w * 0.08, h * 0.6)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC8642B), Color(0xFF7A3414)],
        ).createShader(Rect.fromLTWH(0, h * 0.55, w, h * 0.45)),
    );
    // Rim + oil
    canvas.drawOval(Rect.fromLTRB(w * 0.08, h * 0.55, w * 0.92, h * 0.65), Paint()..color = const Color(0xFFE08A4F));
    canvas.drawOval(Rect.fromLTRB(w * 0.16, h * 0.57, w * 0.84, h * 0.63), Paint()..color = const Color(0xFF8C4A12));
    // Decorative dots
    final dot = Paint()..color = const Color(0xFFFFD27A);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(w * (0.26 + i * 0.12), h * 0.74), w * 0.018, dot);
    }
    if (!lit) return;

    // Flame
    final fx = w / 2 + math.sin(t * 2 * math.pi * 2) * w * 0.015;
    final top = h * (0.12 - flicker * 0.5);
    final flame = Path()
      ..moveTo(w / 2, h * 0.58)
      ..quadraticBezierTo(w * 0.36, h * 0.44, fx, top)
      ..quadraticBezierTo(w * 0.64, h * 0.44, w / 2, h * 0.58)
      ..close();
    canvas.drawPath(
      flame,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, 0.6),
          radius: 0.9,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFE27A), Color(0xFFFF9A1F), Color(0x00FF5A00)],
          stops: [0, 0.25, 0.65, 1],
        ).createShader(Rect.fromLTRB(w * 0.3, top, w * 0.7, h * 0.6)),
    );
  }

  @override
  bool shouldRepaint(DiyaPainter old) => old.t != t || old.lit != lit;
}
