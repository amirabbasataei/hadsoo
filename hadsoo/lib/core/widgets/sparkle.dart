import 'package:flutter/widgets.dart';

/// The design's `skTw` twinkle: [child] fades and shrinks to a quarter of its
/// glow and back, forever, easing in and out.
class Twinkle extends StatefulWidget {
  const Twinkle({
    super.key,
    required this.period,
    required this.delay,
    required this.child,
  });

  /// Seconds for one twinkle cycle.
  final double period;

  /// Seconds; negative values start the cycle partway through, like CSS.
  final double delay;
  final Widget child;

  @override
  State<Twinkle> createState() => _TwinkleState();
}

class _TwinkleState extends State<Twinkle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (widget.period * 1000).round()),
    value: (-widget.delay / widget.period) % 1,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final p = _controller.value;
        // skTw: opacity .25 -> 1 -> .25 and scale .55 -> 1 -> .55, ease-in-out.
        final tri = p < .5 ? p * 2 : (1 - p) * 2;
        final e = const Cubic(.42, 0, .58, 1).transform(tri);
        return Opacity(
          opacity: .25 + .75 * e,
          child: Transform.scale(scale: .55 + .45 * e, child: child),
        );
      },
    ),
  );
}

/// A four-point twinkle: [outer] is the tip radius, [inner] the waist.
class Sparkle extends StatelessWidget {
  const Sparkle({
    super.key,
    required this.outer,
    required this.inner,
    required this.period,
    required this.delay,
  });

  final double outer;
  final double inner;

  /// Seconds for one twinkle cycle.
  final double period;

  /// Seconds; negative values start the cycle partway through, like CSS.
  final double delay;

  @override
  Widget build(BuildContext context) => Twinkle(
    period: period,
    delay: delay,
    child: CustomPaint(
      size: Size.square(outer * 2),
      painter: SparklePainter(outer, inner),
    ),
  );
}

class SparklePainter extends CustomPainter {
  const SparklePainter(
    this.outer,
    this.inner, {
    this.color = const Color(0xFFFFF3C4),
  });

  final double outer;
  final double inner;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final o = outer, k = inner;
    final path = Path()
      ..moveTo(c.dx, c.dy - o)
      ..lineTo(c.dx + k, c.dy - k)
      ..lineTo(c.dx + o, c.dy)
      ..lineTo(c.dx + k, c.dy + k)
      ..lineTo(c.dx, c.dy + o)
      ..lineTo(c.dx - k, c.dy + k)
      ..lineTo(c.dx - o, c.dy)
      ..lineTo(c.dx - k, c.dy - k)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SparklePainter old) =>
      old.outer != outer || old.inner != inner || old.color != color;
}
