import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The page turns over, with the new one on its back.
class FlipTransition extends SceneTransition {
  /// Creates the transition.
  const FlipTransition({
    super.duration = const Duration(milliseconds: 900),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  FlipTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FlipTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final front = p < 0.5;
    final turn = s.sign * (front ? p : p - 1) * math.pi;
    final edge = math.sin(p * math.pi);
    s.draw(
      front ? s.from : s.to,
      matrix: s.place(
        turnY: s.horizontal ? turn : 0,
        turnX: s.horizontal ? 0 : -turn,
        z: edge * s.extent * 0.5,
      ),
      shade: 0.5 * edge,
    );
  }
}
