import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page drops in like a hanging sheet.
class DrapeTransition extends SceneTransition {
  /// Creates the transition.
  const DrapeTransition({
    super.duration = const Duration(milliseconds: 1400),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  DrapeTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return DrapeTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.from, shade: 0.4 * s.t);
    final p = Curves.easeOutCubic.transform(s.t);
    final loose = 1 - p;
    s.sheet(
      s.to,
      point: (u, v) => Offset(
        u * s.width + math.sin(v * math.pi * 3 + u * 9) * 14 * loose * v,
        v * s.height - loose * s.height * (1 + 0.6 * math.sin(u * math.pi)),
      ),
      shade: (u, v) => loose * (0.35 + 0.35 * math.sin(u * math.pi * 8)),
    );
  }
}
