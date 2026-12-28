import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';

/// Colored wavy rings spread out and reveal the new page.
class RippleTransition extends AnimatedTransition {
  /// Creates a ripple transition.
  const RippleTransition({
    this.colors = const [
      Color(0xFF4CC9F0),
      Color(0xFF4361EE),
      Color(0xFF7209B7),
    ],
    this.duration = const Duration(milliseconds: 1100),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.12,
    this.waveHeight = 18,
    this.waveCount = 8,
    this.waveSpins = 1,
  })  : assert(stagger >= 0),
        assert(waveHeight >= 0),
        assert(waveCount >= 0);

  /// Ring colors, leading ring first. May be empty.
  final List<Color> colors;

  @override
  final Duration duration;

  /// Easing of each ring.
  final Curve curve;

  /// Delay between rings, as a fraction of [duration].
  ///
  /// Capped at `0.8 / colors.length` so every ring can finish.
  final double stagger;

  /// Size of the wobble on the edge in logical pixels. 0 gives a clean circle.
  final double waveHeight;

  /// Number of bumps around the edge.
  final int waveCount;

  /// How many times the bumps rotate. Negative reverses the direction.
  final double waveSpins;

  /// Returns a copy with the given fields replaced.
  RippleTransition copyWith({
    List<Color>? colors,
    Duration? duration,
    Curve? curve,
    double? stagger,
    double? waveHeight,
    int? waveCount,
    double? waveSpins,
  }) {
    return RippleTransition(
      colors: colors ?? this.colors,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      stagger: stagger ?? this.stagger,
      waveHeight: waveHeight ?? this.waveHeight,
      waveCount: waveCount ?? this.waveCount,
      waveSpins: waveSpins ?? this.waveSpins,
    );
  }

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  ) {
    return _RippleView(
      animation: animation,
      config: this,
      origin: origin,
      child: child,
    );
  }
}

class _RippleView extends StatelessWidget {
  const _RippleView({
    required this.animation,
    required this.config,
    required this.origin,
    required this.child,
  });

  final Animation<double> animation;
  final RippleTransition config;
  final Offset? origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final count = config.colors.length;
        final stagger =
            count == 0 ? 0.0 : math.min(config.stagger, 0.8 / count);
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
                painter: _RipplePainter(
                  config: config,
                  origin: origin,
                  progress: [for (var i = 0; i < count; i++) layer(i)],
                ),
              ),
            ),
            ClipPath(
              clipper: _RippleClipper(
                config: config,
                origin: origin,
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

/// The wavy circle shared by the colored rings and the page reveal.
Path _ripplePath(
  Size size,
  Offset? origin,
  double progress,
  RippleTransition config,
) {
  if (progress >= 1) return Path()..addRect(Offset.zero & size);
  if (progress <= 0) return Path();

  final center = origin ?? size.center(Offset.zero);

  // Distance to the farthest corner, so the circle covers the whole area.
  final dx = math.max(center.dx, size.width - center.dx);
  final dy = math.max(center.dy, size.height - center.dy);
  final radius = math.sqrt(dx * dx + dy * dy) * progress;

  // The wobble fades in and out, so both ends of the motion are clean.
  final amplitude = math.min(
    config.waveHeight * math.sin(math.pi * progress),
    radius,
  );
  final phase = progress * config.waveSpins * 2 * math.pi;

  const steps = 180;
  final path = Path();
  for (var i = 0; i <= steps; i++) {
    final angle = i / steps * 2 * math.pi;
    final r = radius + amplitude * math.sin(angle * config.waveCount + phase);
    final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  return path..close();
}

class _RipplePainter extends CustomPainter {
  const _RipplePainter({
    required this.config,
    required this.origin,
    required this.progress,
  });

  final RippleTransition config;
  final Offset? origin;
  final List<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < progress.length; i++) {
      canvas.drawPath(
        _ripplePath(size, origin, progress[i], config),
        Paint()..color = config.colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => true;
}

class _RippleClipper extends CustomClipper<Path> {
  const _RippleClipper({
    required this.config,
    required this.origin,
    required this.progress,
  });

  final RippleTransition config;
  final Offset? origin;
  final double progress;

  @override
  Path getClip(Size size) => _ripplePath(size, origin, progress, config);

  @override
  bool shouldReclip(_RippleClipper oldClipper) => true;
}
