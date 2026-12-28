import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The pages swap places, one passing behind the other.
class SwitchTransition extends SceneTransition {
  /// Creates the transition.
  const SwitchTransition({
    super.duration = const Duration(milliseconds: 1200),
    super.direction = WipeDirection.leftToRight,
    super.colors,
    super.backdrop,
  });

  @override
  SwitchTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return SwitchTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    final swing = math.sin(p * math.pi);
    void old() => s.draw(
          s.from,
          matrix: s.place(
            x: -s.sign * swing * s.width * 0.55,
            z: p * s.width * 1.2,
            turnY: s.sign * swing * 0.5,
          ),
          opacity: 1 - s.phase(0.8, 1),
          shade: 0.6 * p,
        );
    void next() => s.draw(
          s.to,
          matrix: s.place(
            x: s.sign * swing * s.width * 0.55,
            z: (1 - p) * s.width * 1.2,
            turnY: -s.sign * swing * 0.5,
          ),
          opacity: s.phase(0, 0.2),
          shade: 0.6 * (1 - p),
        );
    if (p < 0.5) {
      next();
      old();
    } else {
      old();
      next();
    }
  }
}
