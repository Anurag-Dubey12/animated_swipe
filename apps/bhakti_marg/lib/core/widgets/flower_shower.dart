import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Marigold & rose petals falling with sway and spin. Re-triggered by
/// changing [trigger]. Petals are painted procedurally (no image assets).
class FlowerShower extends StatefulWidget {
  const FlowerShower({super.key, required this.trigger, this.count = 46, this.duration = const Duration(milliseconds: 3200), this.loop = false});
  final int trigger;
  final int count;
  final Duration duration;
  final bool loop;

  @override
  State<FlowerShower> createState() => _FlowerShowerState();
}

class _FlowerShowerState extends State<FlowerShower> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late List<_Petal> _petals = _spawn();

  List<_Petal> _spawn() {
    final r = math.Random();
    const colors = [Color(0xFFFF9F1C), Color(0xFFFFBF00), Color(0xFFE63946), Color(0xFFFF6B9A), Color(0xFFFFD166)];
    return List.generate(
      widget.count,
      (_) => _Petal(
        x: r.nextDouble(),
        delay: r.nextDouble() * 0.45,
        speed: 0.75 + r.nextDouble() * 0.5,
        sway: 10 + r.nextDouble() * 26,
        size: 7 + r.nextDouble() * 9,
        spin: (r.nextDouble() - 0.5) * 10,
        color: colors[r.nextInt(colors.length)],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.trigger > 0 || widget.loop) _play();
  }

  void _play() {
    _petals = _spawn();
    widget.loop ? _c.repeat() : _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant FlowerShower old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && widget.trigger > 0) _play();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => _c.isAnimating || _c.value > 0 && _c.value < 1
              ? CustomPaint(painter: _PetalPainter(_petals, _c.value), size: Size.infinite)
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Petal {
  _Petal({required this.x, required this.delay, required this.speed, required this.sway, required this.size, required this.spin, required this.color});
  final double x, delay, speed, sway, size, spin;
  final Color color;
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.petals, this.t);
  final List<_Petal> petals;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in petals) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + local * p.speed * (size.height + 60);
      final x = p.x * size.width + math.sin(local * math.pi * 3 + p.x * 9) * p.sway;
      final fade = local > 0.85 ? (1 - local) / 0.15 : 1.0;
      paint.color = p.color.withValues(alpha: 0.9 * fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * p.spin);
      final path = Path()
        ..moveTo(0, -p.size / 2)
        ..quadraticBezierTo(p.size / 2, 0, 0, p.size / 2)
        ..quadraticBezierTo(-p.size / 2, 0, 0, -p.size / 2);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => old.t != t;
}
