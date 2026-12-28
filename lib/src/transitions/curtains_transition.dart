import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page is drawn apart like a pair of curtains.
class CurtainsTransition extends SceneTransition {
  /// Creates the transition.
  const CurtainsTransition({
    super.duration = const Duration(milliseconds: 1600),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  CurtainsTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return CurtainsTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final p = Scene.ease(s.t);
    s.draw(s.to, shade: 0.5 * (1 - p));
    final half = s.width / 2;
    for (final left in [true, false]) {
      s.sheet(
        s.from,
        part: Rect.fromLTWH(left ? 0 : half, 0, half, s.height),
        columns: 40,
        point: (u, v) {
          // Gathers toward the outer edge, the foot trailing the rail.
          final inner = left ? u : 1 - u;
          final pull = (p * (1.25 - 0.25 * v)).clamp(0.0, 1.0);
          final x = inner * half * (1 - pull) - pull * 2;
          final sag = math.sin(u * math.pi * 6).abs() * 12 * p * v;
          return Offset(left ? x : s.width - x, v * s.height - sag);
        },
        shade: (u, v) =>
            math.min(1, p * 2) * (0.25 + 0.25 * math.sin(u * math.pi * 12)),
      );
    }
  }
}
