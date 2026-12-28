import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'liquid_layers.dart';

/// Liquid rolls in across the screen in crests, or rises in sharp spikes.
///
/// With [spikes] at 0 the front is a rolling wave. With [spikes] above 0 it
/// rises in peaked spikes instead, like a splash. Set [droplets] to throw a
/// spray of detached droplets clear of the front. Either way the new page
/// follows the liquid in.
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
    this.spikes = 0,
    this.droplets = false,
    this.duration = const Duration(milliseconds: 1100),
    this.curve = Curves.easeInOutCubic,
    this.stagger = 0.12,
  })  : assert(waves >= 0),
        assert(amplitude >= 0),
        assert(spikes >= 0),
        assert(stagger >= 0);

  /// Layer colors, first layer leading. May be empty.
  final List<Color> colors;

  /// The edge the liquid comes in from.
  final WipeDirection direction;

  /// Number of rolling crests across the screen. Used when [spikes] is 0.
  final int waves;

  /// Height of the crests or spikes, as a fraction of the screen size along
  /// [direction].
  final double amplitude;

  /// How far the crests or spikes travel during the transition, in full
  /// cycles. Negative reverses the travel.
  final double spins;

  /// Number of sharp spikes across the screen. 0 gives rolling crests
  /// instead, using [waves].
  final int spikes;

  /// Whether a spray of detached droplets is thrown clear of the front.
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
  LiquidWaveTransition copyWith({
    List<Color>? colors,
    WipeDirection? direction,
    int? waves,
    double? amplitude,
    double? spins,
    int? spikes,
    bool? droplets,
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
      spikes: spikes ?? this.spikes,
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
    // `origin` is ignored: the liquid always comes in from the edge in
    // [direction].
    return LiquidLayers(
      animation: animation,
      colors: colors,
      curve: curve,
      stagger: stagger,
      shapeOf: (size, progress, index) {
        var path = liquidCoverPath(size, direction, progress, _lobe);
        if (droplets && index == 0 && progress > 0 && progress < 1) {
          path = Path.combine(
            PathOperation.union,
            path,
            _sprayPath(size, progress),
          );
        }
        return path;
      },
      child: child,
    );
  }

  // Every layer has the same front, so the layers move together like one wave.
  double _lobe(double u, double progress) {
    final fade = math.sin(math.pi * progress);
    final phase = spins * 2 * math.pi * progress;
    if (spikes > 0) {
      // Peaked spikes with flat troughs. The cube keeps the tips sharp.
      final wave = math.max(0.0, math.sin(math.pi * spikes * u + phase));
      return amplitude * fade * wave * wave * wave;
    }
    return amplitude * fade * math.sin(2 * math.pi * waves * u + phase);
  }

  // A spray of detached droplets. Each is thrown out past the front, so it
  // reads as a separate drop rather than part of the surface.
  Path _sprayPath(Size size, double progress) {
    final fade = math.sin(math.pi * progress);
    final horizontal = direction == WipeDirection.leftToRight ||
        direction == WipeDirection.rightToLeft;
    final length = horizontal ? size.width : size.height;
    final breadth = horizontal ? size.height : size.width;
    final reach = length * progress;

    final spray = Path();
    const count = 14;
    for (var k = 0; k < count; k++) {
      // Golden-ratio spacing keeps the drops spread out without a pattern.
      final u = (k * 0.618034 + 0.13) % 1.0;
      final tip = reach + length * _lobe(u, progress);
      final flight = length * (0.12 + 0.2 * ((k * 7) % 5) / 4) * fade;
      final across =
          breadth * (u + 0.03 * math.sin(2 * math.pi * progress + k));
      final radius = length * (0.014 + 0.012 * ((k * 3) % 4) / 3) * fade;
      spray.addOval(
        Rect.fromCircle(
          center: liquidPointAt(size, direction, tip + flight, across),
          radius: radius,
        ),
      );
    }
    return spray;
  }
}
