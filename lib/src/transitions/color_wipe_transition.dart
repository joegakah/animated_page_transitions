import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';

/// Which edge the color wipe starts from, and therefore which way it sweeps.
enum WipeDirection {
  /// Starts at the left edge and sweeps right.
  leftToRight,

  /// Starts at the right edge and sweeps left.
  rightToLeft,

  /// Starts at the top edge and sweeps down.
  topToBottom,

  /// Starts at the bottom edge and sweeps up.
  bottomToTop,
}

/// Solid blocks of color sweep across the screen, then the new page wipes in
/// from the same edge.
class ColorWipeTransition extends AnimatedTransition {
  /// Creates a color wipe transition.
  const ColorWipeTransition({
    this.colors = const [
      Color(0xFFF72585),
      Color(0xFF7209B7),
      Color(0xFF3A0CA3),
    ],
    this.direction = WipeDirection.leftToRight,
    this.curvature = 0,
    this.duration = const Duration(milliseconds: 1000),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.12,
  }) : assert(stagger >= 0);

  /// Block colors, first block leading. May be empty, in which case the page
  /// wipes in alone.
  final List<Color> colors;

  /// Which way the wipe sweeps.
  final WipeDirection direction;

  /// How much the leading edge bows, as a fraction of the screen size along
  /// [direction]. 0 is a straight edge. Positive bulges the middle ahead of
  /// the sides, negative pulls the middle back. Around ±0.5 is a strong arc.
  /// The bow fades out at both ends of the motion.
  final double curvature;

  @override
  final Duration duration;

  /// Easing of each block and of the page reveal.
  final Curve curve;

  /// Delay between blocks, as a fraction of [duration].
  ///
  /// Capped at `0.8 / colors.length` so every block can finish.
  final double stagger;

  /// Returns a copy with the given fields replaced.
  ColorWipeTransition copyWith({
    List<Color>? colors,
    WipeDirection? direction,
    double? curvature,
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    return ColorWipeTransition(
      colors: colors ?? this.colors,
      direction: direction ?? this.direction,
      curvature: curvature ?? this.curvature,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      stagger: stagger ?? this.stagger,
    );
  }

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  ) {
    // `origin` is ignored: a wipe always starts from the edge in [direction].
    return _ColorWipeView(
      animation: animation,
      config: this,
      child: child,
    );
  }
}

class _ColorWipeView extends StatelessWidget {
  const _ColorWipeView({
    required this.animation,
    required this.config,
    required this.child,
  });

  final Animation<double> animation;
  final ColorWipeTransition config;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final count = config.colors.length;
        final stagger = count == 0
            ? 0.0
            : (config.stagger < 0.8 / count ? config.stagger : 0.8 / count);
        final span = 1 - stagger * count;

        // Progress of one layer. Index `count` is the page itself.
        double layer(int index) {
          final raw = ((t - stagger * index) / span).clamp(0.0, 1.0);
          return config.curve.transform(raw);
        }

        // The tree keeps the same shape when finished, so page state is kept.
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: CustomPaint(
                painter: _ColorWipePainter(
                  direction: config.direction,
                  curvature: config.curvature,
                  colors: config.colors,
                  progress: [for (var i = 0; i < count; i++) layer(i)],
                ),
              ),
            ),
            ClipPath(
              clipper: _ColorWipeClipper(
                direction: config.direction,
                curvature: config.curvature,
                progress: layer(count),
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

/// The part of [size] covered by a wipe that is [progress] along [direction].
///
/// The leading edge is a straight line when [curvature] is 0, and an arc
/// bowed by [curvature] otherwise. Returns the whole area at 1 and an empty
/// path at 0.
@visibleForTesting
Path wipeCoverPath(
  Size size,
  WipeDirection direction,
  double progress,
  double curvature,
) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0) return Path();

  final horizontal = direction == WipeDirection.leftToRight ||
      direction == WipeDirection.rightToLeft;
  // [length] runs along the sweep, [breadth] runs across the leading edge.
  final length = horizontal ? size.width : size.height;
  final breadth = horizontal ? size.height : size.width;

  final reach = length * p;
  // The bow is zero at both ends, so a finished or unstarted wipe is clean.
  final bulge = curvature * length * math.sin(math.pi * p);

  // Maps a distance from the starting edge and a position across the edge
  // to a point on screen.
  Offset point(double front, double across) {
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

  const steps = 90;
  final path = Path()..moveTo(point(0, 0).dx, point(0, 0).dy);
  for (var i = 0; i <= steps; i++) {
    final across = breadth * i / steps;
    final front =
        (reach + bulge * math.sin(math.pi * i / steps)).clamp(0.0, length);
    final q = point(front, across);
    path.lineTo(q.dx, q.dy);
  }
  // Walk back along the starting edge to close the shape.
  final end = point(0, breadth);
  path.lineTo(end.dx, end.dy);
  return path..close();
}

class _ColorWipePainter extends CustomPainter {
  const _ColorWipePainter({
    required this.direction,
    required this.curvature,
    required this.colors,
    required this.progress,
  });

  final WipeDirection direction;
  final double curvature;
  final List<Color> colors;
  final List<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Block 0 starts first, so it is the largest and forms the front of the
    // sweep. Later blocks are smaller and drawn over it, so they show behind.
    for (var i = 0; i < progress.length; i++) {
      canvas.drawPath(
        wipeCoverPath(size, direction, progress[i], curvature),
        Paint()..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_ColorWipePainter oldDelegate) => true;
}

class _ColorWipeClipper extends CustomClipper<Path> {
  const _ColorWipeClipper({
    required this.direction,
    required this.curvature,
    required this.progress,
  });

  final WipeDirection direction;
  final double curvature;
  final double progress;

  @override
  Path getClip(Size size) =>
      wipeCoverPath(size, direction, progress, curvature);

  @override
  bool shouldReclip(_ColorWipeClipper oldClipper) => true;
}
