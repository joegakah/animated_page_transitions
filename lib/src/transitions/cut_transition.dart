import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// A hard cut through black.
class CutTransition extends SceneTransition {
  /// Creates the transition.
  const CutTransition({
    super.duration = const Duration(milliseconds: 500),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  CutTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return CutTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    if (s.t < 0.4) {
      s.draw(s.from);
    } else if (s.t > 0.6) {
      s.draw(s.to);
    }
  }
}
