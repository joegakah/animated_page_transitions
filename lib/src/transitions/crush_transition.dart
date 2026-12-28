import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page is crumpled into a ball and tossed away.
class CrushTransition extends SceneTransition {
  /// Creates the transition.
  const CrushTransition({
    super.duration = const Duration(milliseconds: 1600),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  CrushTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return CrushTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    final squeeze = Scene.ease(s.phase(0, 0.65));
    final toss = Curves.easeInCubic.transform(s.phase(0.6, 1));
    final random = math.Random(17);
    const count = 14;
    final noise = [
      for (var i = 0; i < (count + 1) * (count + 1); i++)
        (
          Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5),
          random.nextDouble(),
        ),
    ];
    (Offset, double) at(double u, double v) =>
        noise[(v * count).round() * (count + 1) + (u * count).round()];
    final ball = s.size.shortestSide * 0.22;
    final drop = Offset(s.width * 0.25 * toss, s.height * toss);
    s.sheet(
      s.from,
      columns: count,
      rows: count,
      point: (u, v) {
        final flat = Offset(u * s.width, v * s.height);
        final (jitter, _) = at(u, v);
        // Each corner of the paper ends up somewhere inside the ball.
        final turn = (u * 5 + v * 7 + jitter.dx * 4) + toss * 6;
        final radius = ball * (0.35 + 0.65 * (jitter.dy + 0.5));
        final balled = s.page.center + Offset.fromDirection(turn, radius);
        return Offset.lerp(flat, balled, squeeze)! +
            jitter * (90 * math.sin(squeeze * math.pi)) +
            drop;
      },
      shade: (u, v) => squeeze * at(u, v).$2 * 0.65,
    );
  }
}
