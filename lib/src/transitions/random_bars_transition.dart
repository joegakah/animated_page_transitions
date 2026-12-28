import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page appears in thin bars, in random order.
class RandomBarsTransition extends SceneTransition {
  /// Creates the transition.
  const RandomBarsTransition({
    super.duration = const Duration(milliseconds: 800),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  RandomBarsTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return RandomBarsTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.from);
    // The same seed each frame keeps the order fixed.
    final random = math.Random(21);
    final bars = Path();
    const width = 7.0;
    for (var at = 0.0; at < s.extent; at += width) {
      if (random.nextDouble() >= s.t) continue;
      bars.addRect(
        s.horizontal
            ? Rect.fromLTWH(at, 0, width, s.height)
            : Rect.fromLTWH(0, at, s.width, width),
      );
    }
    s.draw(s.to, clip: bars);
  }
}
