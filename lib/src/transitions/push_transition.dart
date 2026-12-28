import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page pushes the old one off the screen.
class PushTransition extends SceneTransition {
  /// Creates the transition.
  const PushTransition({
    super.duration = const Duration(milliseconds: 700),
    super.direction = WipeDirection.bottomToTop,
    super.colors,
    super.backdrop,
  });

  @override
  PushTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return PushTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.from, offset: s.along(p * s.extent));
    s.draw(s.to, offset: s.along((p - 1) * s.extent));
  }
}
