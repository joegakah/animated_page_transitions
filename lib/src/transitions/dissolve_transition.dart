import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'liquid_layers.dart';

/// The new page appears in small squares, in random order.
class DissolveTransition extends AnimatedTransition {
  /// Creates the transition.
  const DissolveTransition({
    this.blockSize = 28,
    this.colors = const [],
    this.stagger = 0.12,
    this.duration = const Duration(milliseconds: 900),
  }) : assert(blockSize > 0);

  /// Side of each square in logical pixels.
  final double blockSize;

  /// Colors that run through the pattern ahead of the page. May be empty.
  final List<Color> colors;

  /// Delay between color layers, as a fraction of [duration].
  final double stagger;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  DissolveTransition copyWith({
    double? blockSize,
    List<Color>? colors,
    double? stagger,
    Duration? duration,
  }) {
    return DissolveTransition(
      blockSize: blockSize ?? this.blockSize,
      colors: colors ?? this.colors,
      stagger: stagger ?? this.stagger,
      duration: duration ?? this.duration,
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
      curve: Curves.linear,
      stagger: stagger,
      shapeOf: (size, progress, index) => pathAt(size, progress),
      child: child,
    );
  }

  /// The part of a page of [size] that shows at time [t].
  Path pathAt(Size size, double t) {
    // The same seed each frame keeps the order fixed.
    final random = math.Random(5);
    final path = Path();
    for (var y = 0.0; y < size.height; y += blockSize) {
      for (var x = 0.0; x < size.width; x += blockSize) {
        if (random.nextDouble() < t) {
          path.addRect(Rect.fromLTWH(x, y, blockSize, blockSize));
        }
      }
    }
    return path;
  }
}
