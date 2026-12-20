import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Draws the moon lit according to the tithi (0..29).
class MoonPhase extends StatelessWidget {
  const MoonPhase({super.key, required this.tithiIndex, this.size = 44});
  final int tithiIndex;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MoonPainter((tithiIndex + 0.5) / 30));
}

class _MoonPainter extends CustomPainter {
  _MoonPainter(this.phase);
  /// 0 = new moon, 0.5 = full moon.
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r + 3, Paint()..color = const Color(0x33FFE9A8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF3A3550));
    final lit = Paint()..color = const Color(0xFFFFF4D6);
    final k = math.cos(phase * 2 * math.pi); // 1 new, -1 full
    final waxing = phase < 0.5;
    final path = Path()..addArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, waxing ? math.pi : -math.pi);
    final ellipse = Rect.fromCenter(center: c, width: 2 * r * k.abs(), height: 2 * r);
    final terminator = Path()..addOval(ellipse);
    final half = Path.combine(PathOperation.union, path..close(), Path());
    Path litPath;
    if (k > 0) {
      litPath = Path.combine(PathOperation.difference, half, terminator);
    } else {
      litPath = Path.combine(PathOperation.union, half, terminator);
    }
    canvas.drawPath(litPath, lit);
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.phase != phase;
}
