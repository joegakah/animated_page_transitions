import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page grows from the tap to fill the screen.
class ZoomTransition extends SceneTransition {
  /// Creates the transition.
  const ZoomTransition({
    super.duration = const Duration(milliseconds: 700),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  ZoomTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return ZoomTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.from, shade: 0.5 * p);
    s.draw(
      s.to,
      pivot: s.origin ?? s.page.center,
      scale: 0.1 + 0.9 * p,
      opacity: s.phase(0, 0.5),
    );
  }
}
