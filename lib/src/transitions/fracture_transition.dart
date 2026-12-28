import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page shatters and its shards fall away.
class FractureTransition extends SceneTransition {
  /// Creates the transition.
  const FractureTransition({
    super.duration = const Duration(milliseconds: 1500),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  FractureTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FractureTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    final random = math.Random(31);
    const columns = 6;
    const rows = 5;
    // Jittered corners, shared by neighboring shards.
    final corners = [
      for (var j = 0; j <= rows; j++)
        [
          for (var i = 0; i <= columns; i++)
            Offset(
              (i +
                      (i == 0 || i == columns ? 0 : random.nextDouble() - 0.5) *
                          0.7) *
                  s.width /
                  columns,
              (j +
                      (j == 0 || j == rows ? 0 : random.nextDouble() - 0.5) *
                          0.7) *
                  s.height /
                  rows,
            ),
        ],
    ];
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < columns; i++) {
        final a = corners[j][i];
        final b = corners[j][i + 1];
        final c = corners[j + 1][i + 1];
        final d = corners[j + 1][i];
        for (final shard in [
          [a, b, c],
          [a, c, d],
        ]) {
          final middle = (shard[0] + shard[1] + shard[2]) / 3;
          final away = middle - s.page.center;
          final delay = 0.25 * away.distance / s.size.longestSide +
              0.1 * random.nextDouble();
          final spin = (random.nextDouble() - 0.5) * 5;
          final p = ((s.t - delay) / (1 - delay)).clamp(0.0, 1.0);
          final fall = p * p;
          final move = away * (0.7 * p) + Offset(0, s.height * 1.6 * fall);
          final turn = spin * p;
          final target = [
            for (final point in shard)
              middle +
                  move +
                  Offset(
                    (point - middle).dx * math.cos(turn) -
                        (point - middle).dy * math.sin(turn),
                    (point - middle).dx * math.sin(turn) +
                        (point - middle).dy * math.cos(turn),
                  ),
          ];
          s.triangle(s.from, shard, target, shade: p * 0.4);
        }
      }
    }
  }
}
