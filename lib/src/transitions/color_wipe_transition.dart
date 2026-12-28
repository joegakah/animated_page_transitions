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
    this.duration = const Duration(milliseconds: 1000),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.12,
  }) : assert(stagger >= 0);

  /// Block colors, first block leading. May be empty, in which case the page
  /// wipes in alone.
  final List<Color> colors;

  /// Which way the wipe sweeps.
  final WipeDirection direction;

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
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    return ColorWipeTransition(
      colors: colors ?? this.colors,
      direction: direction ?? this.direction,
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
                  colors: config.colors,
                  progress: [for (var i = 0; i < count; i++) layer(i)],
                ),
              ),
            ),
            ClipRect(
              clipper: _ColorWipeClipper(
                direction: config.direction,
                progress: layer(count),
              ),
              clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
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
/// Returns the whole area at 1 and an empty rect at 0.
@visibleForTesting
Rect wipeCoverRect(Size size, WipeDirection direction, double progress) {
  final p = progress.clamp(0.0, 1.0);
  final w = size.width;
  final h = size.height;
  switch (direction) {
    case WipeDirection.leftToRight:
      return Rect.fromLTWH(0, 0, w * p, h);
    case WipeDirection.rightToLeft:
      return Rect.fromLTWH(w * (1 - p), 0, w * p, h);
    case WipeDirection.topToBottom:
      return Rect.fromLTWH(0, 0, w, h * p);
    case WipeDirection.bottomToTop:
      return Rect.fromLTWH(0, h * (1 - p), w, h * p);
  }
}

class _ColorWipePainter extends CustomPainter {
  const _ColorWipePainter({
    required this.direction,
    required this.colors,
    required this.progress,
  });

  final WipeDirection direction;
  final List<Color> colors;
  final List<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Block 0 starts first, so it is the largest and forms the front of the
    // sweep. Later blocks are smaller and drawn over it, so they show behind.
    for (var i = 0; i < progress.length; i++) {
      canvas.drawRect(
        wipeCoverRect(size, direction, progress[i]),
        Paint()..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_ColorWipePainter oldDelegate) => true;
}

class _ColorWipeClipper extends CustomClipper<Rect> {
  const _ColorWipeClipper({
    required this.direction,
    required this.progress,
  });

  final WipeDirection direction;
  final double progress;

  @override
  Rect getClip(Size size) => wipeCoverRect(size, direction, progress);

  @override
  bool shouldReclip(_ColorWipeClipper oldClipper) => true;
}
