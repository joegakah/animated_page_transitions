import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The view pans from one page to the next, stepping back on the way.
class PanTransition extends SceneTransition {
  /// Creates the transition.
  const PanTransition({
    super.duration = const Duration(milliseconds: 1200),
    super.direction = WipeDirection.bottomToTop,
    super.colors,
    super.backdrop,
  });

  @override
  PanTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return PanTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final scale = 1 - 0.2 * math.sin(p * math.pi);
    final gap = s.extent * 1.1;
    s.draw(s.from, scale: scale, offset: s.along(p * gap * scale));
    s.draw(s.to, scale: scale, offset: s.along((p - 1) * gap * scale));
  }
}
