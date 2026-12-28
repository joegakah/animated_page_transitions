import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The pages ride round a wheel below the screen.
class FerrisWheelTransition extends SceneTransition {
  /// Creates the transition.
  const FerrisWheelTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  FerrisWheelTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FerrisWheelTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final hub = Offset(s.width / 2, s.height * 2.2);
    final step = s.sign * 1.1 * math.atan(s.width / s.height);
    s.draw(s.from, pivot: hub, angle: step * p);
    s.draw(s.to, pivot: hub, angle: step * (p - 1));
  }
}
