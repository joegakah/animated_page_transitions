import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page swings open like a pair of doors.
class DoorsTransition extends SceneTransition {
  /// Creates the transition.
  const DoorsTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  DoorsTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return DoorsTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.to, matrix: s.place(z: (1 - p) * s.width), shade: 0.6 * (1 - p));
    final half = s.width / 2;
    for (final left in [true, false]) {
      s.draw(
        s.from,
        part: Rect.fromLTWH(left ? 0 : half, 0, half, s.height),
        matrix: s.place(
          pivot: Offset(left ? 0 : s.width, s.height / 2),
          turnY: (left ? 1 : -1) * p * math.pi / 2,
        ),
        shade: 0.6 * p,
      );
    }
  }
}
