import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'liquid_layers.dart';

/// Bands of color roll across the screen in regular crests, then the new page
/// rolls in behind them.
class LiquidWaveTransition extends AnimatedTransition {
  /// Creates a liquid wave transition.
  const LiquidWaveTransition({
    this.colors = const [
      Color(0xFF4CC9F0),
      Color(0xFF4361EE),
      Color(0xFF7209B7),
    ],
    this.direction = WipeDirection.leftToRight,
    this.waves = 2,
    this.amplitude = 0.08,
    this.spins = 0.5,
    this.duration = const Duration(milliseconds: 1100),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.12,
  })  : assert(waves >= 0),
        assert(amplitude >= 0),
        assert(stagger >= 0);

  /// Band colors, first band leading. May be empty.
  final List<Color> colors;

  /// Which way the wave travels.
  final WipeDirection direction;

  /// Number of crests across the screen. 0 gives a flat front.
  final int waves;

  /// Height of the crests, as a fraction of the screen size along [direction].
  final double amplitude;

  /// How far the crests travel during the transition, in full cycles.
  /// Negative reverses the travel.
  final double spins;

  @override
  final Duration duration;

  /// Easing of each band and of the page reveal.
  final Curve curve;

  /// Delay between bands, as a fraction of [duration].
  ///
  /// Capped at `0.8 / colors.length` so every band can finish.
  final double stagger;

  /// Returns a copy with the given fields replaced.
  LiquidWaveTransition copyWith({
    List<Color>? colors,
    WipeDirection? direction,
    int? waves,
    double? amplitude,
    double? spins,
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    return LiquidWaveTransition(
      colors: colors ?? this.colors,
      direction: direction ?? this.direction,
      waves: waves ?? this.waves,
      amplitude: amplitude ?? this.amplitude,
      spins: spins ?? this.spins,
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
    // `origin` is ignored: the wave always starts from the edge in [direction].
    return LiquidLayers(
      animation: animation,
      colors: colors,
      curve: curve,
      stagger: stagger,
      shapeOf: (size, progress, index) => liquidCoverPath(
        size,
        direction,
        progress,
        (u, p) => _lobe(u, p),
      ),
      child: child,
    );
  }

  // Every band has the same crests, so they move together like one wave.
  double _lobe(double u, double progress) {
    final fade = math.sin(math.pi * progress);
    final phase = spins * 2 * math.pi * progress;
    return amplitude * fade * math.sin(2 * math.pi * waves * u + phase);
  }
}
