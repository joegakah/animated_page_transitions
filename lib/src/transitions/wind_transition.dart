import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page is blown away, rippling as it goes.
class WindTransition extends SceneTransition {
  /// Creates the transition.
  const WindTransition({
    super.duration = const Duration(milliseconds: 1500),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  WindTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return WindTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    s.sheet(
      s.from,
      columns: 40,
      point: (u, v) {
        // The leading edge leaves first.
        final edge = s.sign > 0 ? u : 1 - u;
        final gust = Curves.easeInCubic.transform(
          ((s.t * 1.6) - 0.6 * (1 - edge)).clamp(0.0, 1.0),
        );
        final ripple = math.sin(u * 9 - s.t * 14 + v * 3) * 40 * gust;
        return Offset(
          u * s.width + s.sign * gust * s.width * 1.4,
          v * s.height + ripple - gust * s.height * 0.15,
        );
      },
      shade: (u, v) => s.t * (0.2 + 0.2 * math.sin(u * 9 - s.t * 14 + v * 3)),
    );
  }
}
