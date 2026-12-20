import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/animated_diya.dart';

/// Temple arch with a marigold toran, drawn procedurally.
class MandirArchPainter extends CustomPainter {
  MandirArchPainter({required this.color, required this.gold});
  final Color color;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final arch = Path()
      ..moveTo(w * 0.06, h)
      ..lineTo(w * 0.06, h * 0.32)
      ..quadraticBezierTo(w * 0.06, h * 0.06, w * 0.5, h * 0.02)
      ..quadraticBezierTo(w * 0.94, h * 0.06, w * 0.94, h * 0.32)
      ..lineTo(w * 0.94, h);
    canvas.drawPath(arch, Paint()
      ..color = gold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5);
    canvas.drawPath(arch, Paint()
      ..color = gold.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    // Kalash finial
    final top = Offset(w * 0.5, h * 0.02);
    canvas.drawCircle(top + const Offset(0, -10), 9, Paint()..color = gold);
    canvas.drawRect(Rect.fromCenter(center: top + const Offset(0, -24), width: 3, height: 14), Paint()..color = gold);
    // Marigold toran
    const n = 15;
    final marigold = [const Color(0xFFFF9F1C), const Color(0xFFFFBF00)];
    for (var i = 0; i < n; i++) {
      final t = i / (n - 1);
      final x = w * (0.12 + 0.76 * t);
      final y = h * 0.12 + math.sin(t * math.pi * 3) * 8 + (1 - math.pow((t - 0.5) * 2, 2)) * h * 0.03;
      canvas.drawCircle(Offset(x, y), 7, Paint()..color = marigold[i % 2]);
      if (i % 3 == 1) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 26), Paint()..color = const Color(0xFF2E7D32)..strokeWidth = 2);
        canvas.drawCircle(Offset(x, y + 30), 5, Paint()..color = marigold[(i + 1) % 2]);
      }
    }
  }

  @override
  bool shouldRepaint(MandirArchPainter old) => old.color != color || old.gold != gold;
}

/// Temple bell that swings when [trigger] changes.
class SwingingBell extends StatefulWidget {
  const SwingingBell({super.key, required this.trigger, this.size = 46});
  final int trigger;
  final double size;

  @override
  State<SwingingBell> createState() => _SwingingBellState();
}

class _SwingingBellState extends State<SwingingBell> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didUpdateWidget(covariant SwingingBell old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final angle = math.sin(t * math.pi * 6) * 0.45 * (1 - t);
        return Transform.rotate(angle: angle, alignment: Alignment.topCenter, child: child);
      },
      child: CustomPaint(size: Size(widget.size, widget.size * 1.5), painter: _BellPainter()),
    );
  }
}

class _BellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final chain = Paint()
      ..color = const Color(0xFFB8860B)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h * 0.3), chain);
    final bell = Path()
      ..moveTo(w * 0.5, h * 0.3)
      ..cubicTo(w * 0.15, h * 0.32, w * 0.2, h * 0.75, w * 0.05, h * 0.85)
      ..lineTo(w * 0.95, h * 0.85)
      ..cubicTo(w * 0.8, h * 0.75, w * 0.85, h * 0.32, w * 0.5, h * 0.3);
    canvas.drawPath(
      bell,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFFFFE08A), Color(0xFFD4A62A), Color(0xFF8C6A12)])
            .createShader(Rect.fromLTWH(0, h * 0.3, w, h * 0.55)),
    );
    canvas.drawCircle(Offset(w / 2, h * 0.92), w * 0.09, Paint()..color = const Color(0xFF8C6A12));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Wisps of incense smoke curling upwards (loops while [active]).
class IncenseSmoke extends StatefulWidget {
  const IncenseSmoke({super.key, required this.active});
  final bool active;

  @override
  State<IncenseSmoke> createState() => _IncenseSmokeState();
}

class _IncenseSmokeState extends State<IncenseSmoke> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 5));

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant IncenseSmoke old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.active ? 1 : 0,
      duration: const Duration(milliseconds: 800),
      child: SizedBox(
        width: 70,
        height: 170,
        child: AnimatedBuilder(animation: _c, builder: (_, _) => CustomPaint(painter: _SmokePainter(_c.value))),
      ),
    );
  }
}

class _SmokePainter extends CustomPainter {
  _SmokePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Stick
    canvas.drawLine(Offset(w / 2, h), Offset(w / 2, h * 0.72), Paint()..color = const Color(0xFF5D3A1A)..strokeWidth = 2.5);
    canvas.drawCircle(Offset(w / 2, h * 0.72), 2.5, Paint()..color = const Color(0xFFFF5A1F));
    for (var k = 0; k < 3; k++) {
      final phase = (t + k / 3) % 1;
      final path = Path()..moveTo(w / 2, h * 0.72);
      for (var i = 1; i <= 24; i++) {
        final f = i / 24;
        final y = h * 0.72 - f * h * 0.7 * (0.6 + 0.4 * phase);
        final x = w / 2 + math.sin(f * 6 + phase * 2 * math.pi + k) * (4 + 16 * f);
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.grey.withValues(alpha: 0.35 * (1 - phase))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 + 5 * phase
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
  }

  @override
  bool shouldRepaint(_SmokePainter old) => old.t != t;
}

/// Expanding rings, e.g. the conch's sound or water offered as abhishek.
class RippleBurst extends StatefulWidget {
  const RippleBurst({super.key, required this.trigger, required this.color, this.rings = 3, this.size = 320});
  final int trigger;
  final Color color;
  final int rings;
  final double size;

  @override
  State<RippleBurst> createState() => _RippleBurstState();
}

class _RippleBurstState extends State<RippleBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didUpdateWidget(covariant RippleBurst old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && widget.trigger > 0) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(size: Size.square(widget.size), painter: _RipplePainter(_c.value, widget.color, widget.rings)),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t, this.color, this.rings);
  final double t;
  final Color color;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final c = size.center(Offset.zero);
    for (var i = 0; i < rings; i++) {
      final local = (t - i * 0.18).clamp(0.0, 1.0);
      if (local == 0) continue;
      canvas.drawCircle(
        c,
        size.width / 2 * local,
        Paint()
          ..color = color.withValues(alpha: 0.6 * (1 - local))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}

/// Brass aarti plate with a lit diya, orbiting the deity clockwise.
class AartiOrbit extends StatefulWidget {
  const AartiOrbit({super.key, required this.active, required this.radius});
  final bool active;
  final double radius;

  @override
  State<AartiOrbit> createState() => _AartiOrbitState();
}

class _AartiOrbitState extends State<AartiOrbit> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant AartiOrbit old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.active ? 1 : 0,
      duration: const Duration(milliseconds: 500),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          // Traditional aarti: clockwise circles in front of the deity.
          final a = _c.value * 2 * math.pi - math.pi / 2;
          return Transform.translate(offset: Offset(math.cos(a) * widget.radius, math.sin(a) * widget.radius * 0.9), child: child);
        },
        child: Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [Color(0xFFFFE08A), Color(0xFFD4A62A), Color(0xFF9C7416)]),
            boxShadow: [BoxShadow(color: const Color(0xFFFFC46B).withValues(alpha: 0.6), blurRadius: 24)],
          ),
          alignment: Alignment.center,
          child: const AnimatedDiya(size: 40),
        ),
      ),
    );
  }
}
