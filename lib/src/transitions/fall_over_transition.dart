import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page topples away, hinged at its foot.
class FallOverTransition extends SceneTransition {
  /// Creates the transition.
  const FallOverTransition({
    super.duration = const Duration(milliseconds: 1100),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  FallOverTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FallOverTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Curves.easeInCubic.transform(s.t);
    s.draw(s.to, shade: 0.4 * (1 - p));
    s.draw(
      s.from,
      matrix: s.place(
        pivot: s.page.bottomCenter,
        turnX: -p * math.pi / 2,
      ),
      shade: 0.6 * p,
    );
  }
}
