import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The view circles round from one page to the next.
class OrbitTransition extends SceneTransition {
  /// Creates the transition.
  const OrbitTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  OrbitTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return OrbitTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final turn = s.sign * math.pi * 0.42;
    final back = math.sin(p * math.pi) * s.width * 0.25;
    Matrix4 at(double angle) => s.place(
          depth: s.width * 0.9,
          turnY: angle,
          z: back,
        );
    void old() => s.draw(
          s.from,
          matrix: at(-turn * p),
          opacity: 1 - s.phase(0.7, 1),
          shade: 0.5 * p,
        );
    void next() => s.draw(
          s.to,
          matrix: at(turn * (1 - p)),
          opacity: s.phase(0, 0.3),
          shade: 0.5 * (1 - p),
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
