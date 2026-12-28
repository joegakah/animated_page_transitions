import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'pattern_reveal.dart';

/// The new page appears in small squares, in random order.
class DissolveTransition extends AnimatedTransition {
  /// Creates the transition.
  const DissolveTransition({
    this.blockSize = 28,
    this.duration = const Duration(milliseconds: 900),
  }) : assert(blockSize > 0);

  /// Side of each square in logical pixels.
  final double blockSize;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  DissolveTransition copyWith({
    double? blockSize,
    Duration? duration,
  }) {
    return DissolveTransition(
      blockSize: blockSize ?? this.blockSize,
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
    return PatternReveal(
      animation: animation,
      pathOf: pathAt,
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
