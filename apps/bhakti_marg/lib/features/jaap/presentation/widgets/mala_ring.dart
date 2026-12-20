import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 108 rudraksha-style beads around a guru bead (sumeru). Beads already
/// chanted in the current mala glow in the theme colour; the outer arc shows
/// progress towards the session target.
class MalaRing extends StatelessWidget {
  const MalaRing({super.key, required this.beadInMala, required this.targetProgress, required this.pulse, required this.primary, required this.glow});
  final int beadInMala;
  final double targetProgress;
  /// 0..1 ripple animation value from the latest tap.
  final double pulse;
  final Color primary;
  final Color glow;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: beadInMala.toDouble()),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, animatedBead, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: targetProgress),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        builder: (context, p, _) => CustomPaint(
          painter: _MalaPainter(bead: animatedBead, progress: p, pulse: pulse, primary: primary, glow: glow, dark: Theme.of(context).brightness == Brightness.dark),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _MalaPainter extends CustomPainter {
  _MalaPainter({required this.bead, required this.progress, required this.pulse, required this.primary, required this.glow, required this.dark});
  final double bead;
  final double progress;
  final double pulse;
  final Color primary;
  final Color glow;
  final bool dark;

  static const _beads = 108;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final r = outer * 0.80;
    final beadR = (2 * math.pi * r / _beads) * 0.42;

    // Tap ripple
    if (pulse > 0 && pulse < 1) {
      canvas.drawCircle(
        c,
        r * (0.55 + 0.5 * pulse),
        Paint()
          ..color = glow.withValues(alpha: 0.45 * (1 - pulse))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - pulse),
      );
    }

    // Target progress arc
    final track = Paint()
      ..color = primary.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, outer * 0.95, track);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: outer * 0.95),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        track
          ..color = primary
          ..shader = SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: 3 * math.pi / 2,
            colors: [glow, primary],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(Rect.fromCircle(center: c, radius: outer * 0.95)),
      );
    }

    // Thread
    canvas.drawCircle(c, r, Paint()
      ..color = (dark ? Colors.white : Colors.brown).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2);

    final wood = dark ? const Color(0xFF6B4A33) : const Color(0xFFA0714F);
    final woodHi = dark ? const Color(0xFF8E6A4E) : const Color(0xFFC79A75);
    final done = bead.floor();
    for (var i = 0; i < _beads; i++) {
      final a = -math.pi / 2 + (i + 0.5) * 2 * math.pi / (_beads + 1) + math.pi / (_beads + 1);
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      final isDone = i < done;
      final isCurrent = i == done;
      final rr = isCurrent ? beadR * 1.45 : beadR;
      if (isDone || isCurrent) {
        canvas.drawCircle(p, rr * 1.9, Paint()..color = glow.withValues(alpha: isCurrent ? 0.5 : 0.18)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      }
      canvas.drawCircle(
        p,
        rr,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.4),
            colors: isDone || isCurrent ? [Color.lerp(glow, Colors.white, 0.4)!, primary] : [woodHi, wood],
          ).createShader(Rect.fromCircle(center: p, radius: rr)),
      );
    }

    // Guru bead (sumeru) with tassel at the top
    final top = c + Offset(0, -r);
    canvas.drawCircle(top, beadR * 2.0, Paint()..color = const Color(0xFFD4A62A));
    canvas.drawCircle(top, beadR * 1.2, Paint()..color = const Color(0xFFFFE08A));
    final tassel = Paint()
      ..color = const Color(0xFFE4572E)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var k = -2; k <= 2; k++) {
      canvas.drawLine(top + Offset(k * 1.6, -beadR * 2), top + Offset(k * 3.0, -beadR * 2 - outer * 0.07), tassel);
    }
  }

  @override
  bool shouldRepaint(_MalaPainter old) =>
      old.bead != bead || old.progress != progress || old.pulse != pulse || old.primary != primary || old.dark != dark;
}
