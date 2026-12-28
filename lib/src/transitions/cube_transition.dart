import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The pages are two sides of a turning cube.
class CubeTransition extends SceneTransition {
  /// Creates the transition.
  const CubeTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  CubeTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return CubeTransition(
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
    final back = math.sin(p * math.pi) * s.extent * 0.45;
    Matrix4 side(double angle) => s.place(
          depth: s.extent / 2,
          turnY: s.horizontal ? angle : 0,
          turnX: s.horizontal ? 0 : -angle,
          z: back,
        );
    void old() => s.draw(s.from, matrix: side(-turn * p), shade: 0.6 * p);
    void next() =>
        s.draw(s.to, matrix: side(turn * (1 - p)), shade: 0.6 * (1 - p));
    if (p < 0.5) {
      next();
      old();
    } else {
      old();
      next();
    }
  }
}
