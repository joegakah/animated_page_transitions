import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page fades into the new one.
class CrossFadeTransition extends SceneTransition {
  /// Creates the transition.
  const CrossFadeTransition({
    super.duration = const Duration(milliseconds: 600),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  CrossFadeTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return CrossFadeTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.from);
    s.draw(s.to, opacity: s.t);
  }
}
