import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The pages ride past on a belt, angled to the viewer.
class ConveyorTransition extends SceneTransition {
  /// Creates the transition.
  const ConveyorTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  ConveyorTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return ConveyorTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final lean = math.sin(p * math.pi);
    Matrix4 at(double place) => s.place(
          x: s.sign * place * s.width * 0.95,
          z: lean * s.width * 0.35,
          turnY: s.sign * lean * 0.45,
        );
    s.draw(s.from, matrix: at(p));
    s.draw(s.to, matrix: at(p - 1));
  }
}
