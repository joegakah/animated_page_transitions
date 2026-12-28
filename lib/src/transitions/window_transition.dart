import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page closes in from both sides like window shutters.
class WindowTransition extends SceneTransition {
  /// Creates the transition.
  const WindowTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  WindowTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return WindowTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.from, matrix: s.place(z: p * s.width), shade: 0.6 * p);
    final half = s.width / 2;
    for (final left in [true, false]) {
      s.draw(
        s.to,
        part: Rect.fromLTWH(left ? 0 : half, 0, half, s.height),
        matrix: s.place(
          pivot: Offset(left ? 0 : s.width, s.height / 2),
          turnY: (left ? 1 : -1) * (1 - p) * math.pi / 2,
        ),
        shade: 0.6 * (1 - p),
      );
    }
  }
}
