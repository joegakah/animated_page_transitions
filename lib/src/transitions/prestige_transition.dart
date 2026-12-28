import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page is whipped away like a magician's cloth.
class PrestigeTransition extends SceneTransition {
  /// Creates the transition.
  const PrestigeTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  PrestigeTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return PrestigeTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    s.sheet(
      s.from,
      point: (u, v) {
        // The middle is snatched first and the corners follow.
        final lead = math.sin(u * math.pi);
        final lift = Curves.easeInCubic.transform(
          (s.t * 1.4 - 0.4 * (1 - lead)).clamp(0.0, 1.0),
        );
        final pinch = (s.width / 2 - u * s.width) * lift * 0.5 * v;
        return Offset(
          u * s.width + pinch,
          v * s.height - lift * s.height * 1.6 + lead * lift * 40 * v,
        );
      },
      shade: (u, v) => s.t * (0.3 + 0.3 * math.sin(u * math.pi * 7)),
    );
  }
}
