import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'liquid_layers.dart';

/// Foam billows out of a corner in layered crests, washing the page in
/// behind it. Droplets fly off the leading edge.
class FoamWaveTransition extends AnimatedTransition {
  /// Creates a foam wave transition.
  const FoamWaveTransition({
    this.colors = const [
      Color(0xFFE8FFFC),
      Color(0xFF7EE3E8),
      Color(0xFF1F8FA0),
      Color(0xFF0B5C70),
    ],
    this.crests = 5,
    this.billow = 0.12,
    this.spins = 0.3,
    this.droplets = true,
    this.duration = const Duration(milliseconds: 1300),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.1,
  })  : assert(crests >= 0),
        assert(billow >= 0),
        assert(stagger >= 0);

  /// Layer colors, outermost (the foam) first. May be empty.
  final List<Color> colors;

  /// Number of billows around the front.
  final int crests;

  /// Height of the billows, as a fraction of the screen diagonal.
  final double billow;

  /// How far the billows travel during the transition, in full cycles.
  /// Negative reverses the travel.
  final double spins;

  /// Whether droplets fly off the outer layer.
  final bool droplets;

  @override
  final Duration duration;

  /// Easing of each layer and of the page reveal.
  final Curve curve;

  /// Delay between layers, as a fraction of [duration].
  ///
  /// Capped at `0.8 / colors.length` so every layer can finish.
  final double stagger;

  /// Returns a copy with the given fields replaced.
  FoamWaveTransition copyWith({
    List<Color>? colors,
    int? crests,
    double? billow,
    double? spins,
    bool? droplets,
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    return FoamWaveTransition(
      colors: colors ?? this.colors,
      crests: crests ?? this.crests,
      billow: billow ?? this.billow,
      spins: spins ?? this.spins,
      droplets: droplets ?? this.droplets,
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
    return LiquidLayers(
      animation: animation,
      colors: colors,
      curve: curve,
      stagger: stagger,
      shapeOf: (size, progress, index) => foamCoverPath(
        size,
        progress,
        index: index,
        origin: origin,
        crests: crests,
        billow: billow,
        spins: spins,
        droplets: droplets,
      ),
      child: child,
    );
  }
}

/// The area covered by the foam layer at [index] when it is [progress] along.
///
/// The front grows as a circle from [origin], or from the bottom-right corner
/// when [origin] is null, and billows by [billow]. Returns the whole area at 1
/// and an empty path at 0.
Path foamCoverPath(
  Size size,
  double progress, {
  required int index,
  Offset? origin,
  int crests = 5,
  double billow = 0.12,
  double spins = 0.3,
  bool droplets = true,
}) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0) return Path();
  if (p >= 1) return Path()..addRect(Offset.zero & size);

  final center = origin ?? size.bottomRight(Offset.zero);
  // Distance to the farthest corner, so a finished front covers everything.
  final dx = math.max(center.dx, size.width - center.dx);
  final dy = math.max(center.dy, size.height - center.dy);
  final maxRadius = math.sqrt(dx * dx + dy * dy);
  final reach = maxRadius * p;
  // The billow fades out at both ends, so the motion starts and ends clean.
  final fade = math.sin(math.pi * p);
  final amplitude = billow * maxRadius * fade;
  // Layers get different phases, so their billows do not line up exactly.
  final phase = spins * 2 * math.pi * p + index * 0.9;

  double radiusAt(double theta) {
    final bump = 0.65 * math.sin(crests * theta + phase) +
        0.35 * math.sin((2 * crests + 1) * theta - 1.3 * phase);
    return math.max(0.0, reach + amplitude * bump);
  }

  Offset pointAt(double theta, double radius) =>
      center + Offset(math.cos(theta), math.sin(theta)) * radius;

  const steps = 180;
  var path = Path();
  for (var i = 0; i <= steps; i++) {
    final theta = 2 * math.pi * i / steps;
    final q = pointAt(theta, radiusAt(theta));
    if (i == 0) {
      path.moveTo(q.dx, q.dy);
    } else {
      path.lineTo(q.dx, q.dy);
    }
  }
  path.close();

  // Droplets are part of the outer foam, so they fly off the leading edge.
  if (droplets && index == 0 && fade > 0) {
    final drops = Path();
    for (var k = 0; k < 8; k++) {
      final theta = 2 * math.pi * k / 8 + 0.35 * math.sin(2.1 * k);
      final size = 1 + k % 3;
      final distance =
          radiusAt(theta) + maxRadius * fade * (0.05 + 0.04 * size);
      final radius = maxRadius * 0.012 * size * fade;
      drops.addOval(
        Rect.fromCircle(center: pointAt(theta, distance), radius: radius),
      );
    }
    path = Path.combine(PathOperation.union, path, drops);
  }
  return path;
}
