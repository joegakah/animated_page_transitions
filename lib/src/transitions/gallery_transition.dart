import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The pages pass by like pictures on a gallery wall.
class GalleryTransition extends SceneTransition {
  /// Creates the transition.
  const GalleryTransition({
    super.duration = const Duration(milliseconds: 1200),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  GalleryTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return GalleryTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final back = math.sin(p * math.pi);
    Matrix4 at(double place) => s.place(
          x: s.sign * place * s.width * 1.1,
          z: back * s.width * 0.6 + place.abs() * s.width * 0.3,
          turnY: -s.sign * place * 0.7,
        );
    s.draw(s.from, matrix: at(p), shade: 0.5 * p);
    s.draw(s.to, matrix: at(p - 1), shade: 0.5 * (1 - p));
  }
}
