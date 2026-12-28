import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page turns away on a hinge as the new one swings in.
class RotateTransition extends SceneTransition {
  /// Creates the transition.
  const RotateTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  RotateTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return RotateTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final hinge = Offset(s.sign > 0 ? s.width : 0, s.height / 2);
    final other = Offset(s.width - hinge.dx, s.height / 2);
    s.draw(
      s.from,
      matrix: s.place(pivot: hinge, turnY: -s.sign * p * math.pi / 2),
      shade: 0.6 * p,
    );
    s.draw(
      s.to,
      matrix: s.place(pivot: other, turnY: s.sign * (1 - p) * math.pi / 2),
      shade: 0.6 * (1 - p),
    );
  }
}
