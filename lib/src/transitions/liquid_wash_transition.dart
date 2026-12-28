import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'liquid_layers.dart';

/// Colors wash across the screen like spilled liquid: uneven, soft-edged
/// fronts that churn as they go. The new page is washed in behind them.
class LiquidWashTransition extends AnimatedTransition {
  /// Creates a liquid wash transition.
  const LiquidWashTransition({
    this.colors = const [
      Color(0xFFF72585),
      Color(0xFF7209B7),
      Color(0xFF3A0CA3),
    ],
    this.direction = WipeDirection.leftToRight,
    this.turbulence = 0.1,
    this.softness = 14,
    this.duration = const Duration(milliseconds: 1400),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.14,
  })  : assert(turbulence >= 0),
        assert(softness >= 0),
        assert(stagger >= 0);

  /// Wash colors, first color leading. May be empty.
  final List<Color> colors;

  /// Which way the liquid flows.
  final WipeDirection direction;

  /// How uneven the front is, as a fraction of the screen size along
  /// [direction]. 0 is a straight front.
  final double turbulence;

  /// Softness of each color's edge, as a blur radius in logical pixels.
  /// 0 is a hard edge.
  final double softness;

  @override
  final Duration duration;

  /// Easing of each wash and of the page reveal.
  final Curve curve;

  /// Delay between washes, as a fraction of [duration].
  ///
  /// Capped at `0.8 / colors.length` so every wash can finish.
  final double stagger;

  /// Returns a copy with the given fields replaced.
  LiquidWashTransition copyWith({
    List<Color>? colors,
    WipeDirection? direction,
    double? turbulence,
    double? softness,
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    return LiquidWashTransition(
      colors: colors ?? this.colors,
      direction: direction ?? this.direction,
      turbulence: turbulence ?? this.turbulence,
      softness: softness ?? this.softness,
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
    // `origin` is ignored: the wash always starts from the edge in [direction].
    return LiquidLayers(
      animation: animation,
      colors: colors,
      curve: curve,
      stagger: stagger,
      blur: softness,
      // Each layer gets its own seed, so the washes churn differently.
      shapeOf: (size, progress, index) => liquidCoverPath(
        size,
        direction,
        progress,
        (u, p) => _lobe(u, p, index * 1.7),
      ),
      child: child,
    );
  }

  // Two uneven waves with different speeds make the front look churned.
  double _lobe(double u, double progress, double seed) {
    final fade = math.sin(math.pi * progress);
    final a = math.sin(2 * math.pi * 2 * u + 2 * math.pi * progress + seed);
    final b = math.sin(
      2 * math.pi * 5 * u - 3 * math.pi * progress + seed * 2.3,
    );
    return turbulence * fade * (0.6 * a + 0.4 * b);
  }
}
