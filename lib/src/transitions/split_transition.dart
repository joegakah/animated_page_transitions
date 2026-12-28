import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page parts from the middle to show the new one.
class SplitTransition extends SceneTransition {
  /// Creates the transition.
  const SplitTransition({
    super.duration = const Duration(milliseconds: 800),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  SplitTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return SplitTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final open = Scene.ease(s.t);
    s.draw(s.from);
    final window = s.horizontal
        ? Rect.fromCenter(
            center: s.page.center,
            width: s.width * open,
            height: s.height,
          )
        : Rect.fromCenter(
            center: s.page.center,
            width: s.width,
            height: s.height * open,
          );
    s.draw(s.to, clip: Path()..addRect(window));
  }
}
