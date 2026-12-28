import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// Seen from inside a box that turns to the next wall.
class BoxTransition extends SceneTransition {
  /// Creates the transition.
  const BoxTransition({
    super.duration = const Duration(milliseconds: 1200),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  BoxTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return BoxTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final turn = s.sign * math.pi / 2;
    final back = math.sin(p * math.pi) * s.extent * 0.25;
    Matrix4 wall(double angle) => s.place(
          depth: -s.extent / 2,
          turnY: s.horizontal ? angle : 0,
          turnX: s.horizontal ? 0 : -angle,
          z: back,
        );
    void old() => s.draw(s.from, matrix: wall(turn * p), shade: 0.6 * p);
    void next() => s.draw(
          s.to,
          matrix: wall(-turn * (1 - p)),
          shade: 0.6 * (1 - p),
        );
    if (p < 0.5) {
      next();
      old();
    } else {
      old();
      next();
    }
  }
}
