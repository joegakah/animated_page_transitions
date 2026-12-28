import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page is swept in like the hand of a clock.
class ClockTransition extends SceneTransition {
  /// Creates the transition.
  const ClockTransition({
    super.duration = const Duration(milliseconds: 1000),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  ClockTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return ClockTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.from);
    final sweep = 2 * math.pi * Scene.ease(s.t);
    final slice = Path()
      ..moveTo(s.page.center.dx, s.page.center.dy)
      ..arcTo(
        Rect.fromCircle(
          center: s.page.center,
          radius: s.size.longestSide,
        ),
        -math.pi / 2,
        math.min(sweep, 2 * math.pi - 0.0001),
        false,
      )
      ..close();
    s.draw(s.to, clip: slice);
  }
}
