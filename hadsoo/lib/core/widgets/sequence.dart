import 'package:flutter/widgets.dart';

/// Rebuilds [builder] with the current time (seconds) of a sequence.
class SequenceBuilder extends StatelessWidget {
  const SequenceBuilder({
    super.key,
    required this.sequence,
    required this.builder,
  });

  final Animation<double> sequence;
  final Widget Function(BuildContext context, double t) builder;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: sequence,
    builder: (context, _) => builder(context, sequence.value),
  );
}

/// Opacity plus translate / scale / rotate, the way the design's keyframes
/// animate most elements.
class Fx extends StatelessWidget {
  const Fx({
    super.key,
    this.opacity = 1,
    this.dx = 0,
    this.dy = 0,
    this.scale = 1,
    this.rotation = 0,
    required this.child,
  });

  final double opacity;
  final double dx;
  final double dy;
  final double scale;
  final double rotation;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity.clamp(0, 1),
    child: Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..rotateZ(rotation)
        ..scaleByDouble(scale, scale, 1, 1),
      child: child,
    ),
  );
}
