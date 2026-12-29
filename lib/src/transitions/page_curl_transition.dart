import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page curls over like the leaf of a book.
class PageCurlTransition extends SceneTransition {
  /// Creates the transition.
  const PageCurlTransition({
    super.duration = const Duration(milliseconds: 1400),
    super.direction = WipeDirection.rightToLeft,
    super.colors,
    super.backdrop,
  });

  @override
  PageCurlTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return PageCurlTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    final p = Scene.ease(s.t);
    final radius = s.width * 0.11;
    // Where the paper leaves the flat and starts to roll.
    final fold = s.width - p * (s.width + 2 * radius);
    double curl(double x) => ((x - fold) / radius).clamp(0.0, math.pi);
    s.sheet(
      s.from,
      columns: 80,
      rows: 2,
      point: (u, v) {
        final flat = (s.sign < 0 ? u : 1 - u) * s.width;
        var x = flat;
        if (flat > fold) {
          final turn = curl(flat);
          x = fold + radius * math.sin(turn);
          // Past half a turn it lies back over itself.
          x -= math.max(0, flat - fold - math.pi * radius);
        }
        final lift = (1 - math.cos(curl(flat))) / 2;
        final y = v * s.height + (v - 0.5) * lift * 30;
        return Offset(s.sign < 0 ? x : s.width - x, y);
      },
      shade: (u, v) {
        final flat = (s.sign < 0 ? u : 1 - u) * s.width;
        return flat <= fold ? 0 : 0.45 * math.sin(curl(flat) * 0.75);
      },
    );
    // The back of the paper, lying over what is still flat, is paler.
    final back = s.width - fold - math.pi * radius;
    if (back > 0) {
      final left = fold - back;
      s.canvas.drawRect(
        Rect.fromLTWH(
          s.sign < 0 ? left : s.width - left - back,
          0,
          back,
          s.height,
        ),
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6),
      );
    }
  }
}
