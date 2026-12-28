import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The view flies through the old page to reach the new one.
class FlyThroughTransition extends SceneTransition {
  /// Creates the transition.
  const FlyThroughTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  FlyThroughTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FlyThroughTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.to, scale: 0.4 + 0.6 * p, opacity: s.phase(0, 0.6));
    s.draw(s.from, scale: 1 + 2.5 * p, opacity: 1 - s.phase(0.1, 0.7));
  }
}
