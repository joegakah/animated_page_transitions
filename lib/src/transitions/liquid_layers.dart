import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'color_wipe_transition.dart';

/// Extra distance of a liquid front past its straight position, given the
/// position [u] across the screen (0 to 1) and the layer [progress] (0 to 1).
///
/// Returns a fraction of the sweep length. Positive pushes the front ahead.
typedef LiquidLobe = double Function(double u, double progress);

/// The area covered by a liquid front that is [progress] along [direction].
///
/// The front is straight plus the bulge from [lobe]. Returns the whole area
/// at 1 and an empty path at 0. [lobe] must return 0 at both ends of the
/// motion so the transition starts and finishes cleanly.
Path liquidCoverPath(
  Size size,
  WipeDirection direction,
  double progress,
  LiquidLobe lobe,
) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0) return Path();
  if (p >= 1) return Path()..addRect(Offset.zero & size);

  final horizontal = direction == WipeDirection.leftToRight ||
      direction == WipeDirection.rightToLeft;
  // [length] runs along the sweep, [breadth] runs across the front.
  final length = horizontal ? size.width : size.height;
  final breadth = horizontal ? size.height : size.width;
  final reach = length * p;

  const steps = 120;
  final start = liquidPointAt(size, direction, 0, 0);
  final path = Path()..moveTo(start.dx, start.dy);
  for (var i = 0; i <= steps; i++) {
    final u = i / steps;
    final front = (reach + length * lobe(u, p)).clamp(0.0, length);
    final q = liquidPointAt(size, direction, front, breadth * u);
    path.lineTo(q.dx, q.dy);
  }
  // Walk back along the starting edge to close the shape.
  final end = liquidPointAt(size, direction, 0, breadth);
  path.lineTo(end.dx, end.dy);
  return path..close();
}

/// Maps a distance from the starting edge of [direction] and a position
/// [across] that edge to a point on screen.
Offset liquidPointAt(
  Size size,
  WipeDirection direction,
  double front,
  double across,
) {
  switch (direction) {
    case WipeDirection.leftToRight:
      return Offset(front, across);
    case WipeDirection.rightToLeft:
      return Offset(size.width - front, across);
    case WipeDirection.topToBottom:
      return Offset(across, front);
    case WipeDirection.bottomToTop:
      return Offset(across, size.height - front);
  }
}

/// The path of the layer at [index] when its progress is [progress].
///
/// Index `colors.length` is the page. The path must be empty at 0 and cover
/// the whole area at 1.
typedef LiquidShape = Path Function(Size size, double progress, int index);

/// Stacked liquid layers over [child], one per color, then the page.
///
/// The tree keeps the same shape for every value, so page state survives.
class LiquidLayers extends StatelessWidget {
  /// Creates the layers.
  const LiquidLayers({
    super.key,
    required this.animation,
    required this.colors,
    required this.curve,
    required this.stagger,
    required this.shapeOf,
    required this.child,
    this.blur = 0,
  });

  /// The transition animation, from 0 to 1.
  final Animation<double> animation;

  /// Layer colors, first layer leading.
  final List<Color> colors;

  /// Easing of each layer.
  final Curve curve;

  /// Delay between layers, as a fraction of the animation.
  final double stagger;

  /// The shape of each layer. See [LiquidShape].
  final LiquidShape shapeOf;

  /// The page being revealed.
  final Widget child;

  /// Softness of each color's edge, as a blur radius. 0 is a hard edge.
  final double blur;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final count = colors.length;
        final gap = count == 0 ? 0.0 : math.min(stagger, 0.8 / count);
        final span = 1 - gap * count;

        double progressOf(int index) {
          final raw = ((t - gap * index) / span).clamp(0.0, 1.0);
          return curve.transform(raw);
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: CustomPaint(
                painter: _LiquidPainter(
                  colors: colors,
                  blur: blur,
                  progress: [for (var i = 0; i < count; i++) progressOf(i)],
                  shapeOf: shapeOf,
                ),
              ),
            ),
            ClipPath(
              clipper: _LiquidClipper(
                progress: progressOf(count),
                index: count,
                shapeOf: shapeOf,
              ),
              clipBehavior: animation.isCompleted ? Clip.none : Clip.antiAlias,
              child: child,
            ),
          ],
        );
      },
    );
  }
}

class _LiquidPainter extends CustomPainter {
  const _LiquidPainter({
    required this.colors,
    required this.blur,
    required this.progress,
    required this.shapeOf,
  });

  final List<Color> colors;
  final double blur;
  final List<double> progress;
  final LiquidShape shapeOf;

  @override
  void paint(Canvas canvas, Size size) {
    // Layer 0 starts first, so it is the largest and forms the front of the
    // sweep. Later layers are smaller and drawn over it.
    for (var i = 0; i < progress.length; i++) {
      final paint = Paint()..color = colors[i];
      if (blur > 0) {
        paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      }
      canvas.drawPath(shapeOf(size, progress[i], i), paint);
    }
  }

  @override
  bool shouldRepaint(_LiquidPainter oldDelegate) => true;
}

class _LiquidClipper extends CustomClipper<Path> {
  const _LiquidClipper({
    required this.progress,
    required this.index,
    required this.shapeOf,
  });

  final double progress;
  final int index;
  final LiquidShape shapeOf;

  @override
  Path getClip(Size size) => shapeOf(size, progress, index);

  @override
  bool shouldReclip(_LiquidClipper oldClipper) => true;
}
