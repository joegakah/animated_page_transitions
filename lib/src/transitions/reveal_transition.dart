import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page drifts away as it fades, and the new one settles in.
class RevealTransition extends SceneTransition {
  /// Creates the transition.
  const RevealTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  RevealTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return RevealTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final out = Scene.ease(s.phase(0, 0.75));
    final arrive = Scene.ease(s.phase(0.2, 0.9));
    s.draw(s.to, opacity: arrive, offset: s.along((arrive - 1) * 40));
    s.draw(s.from, opacity: 1 - out, offset: s.along(out * s.extent * 0.2));
  }
}
