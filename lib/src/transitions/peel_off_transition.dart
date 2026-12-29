import 'package:flutter/widgets.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page is peeled off from its bottom corner.
class PeelOffTransition extends SceneTransition {
  /// Creates the transition.
  const PeelOffTransition({
    super.duration = const Duration(milliseconds: 1300),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  PeelOffTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return PeelOffTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    // The crease runs at 45 degrees from the bottom right to the top left.
    // Points with x + y above [crease] have been lifted.
    final crease = (s.width + s.height) * (1 - Scene.ease(s.t));
    final far = (s.width + s.height) * 2;
    final kept = Path()
      ..addPolygon(
        [
          Offset(-far, -far),
          Offset(crease + far, -far),
          Offset(-far, crease + far),
        ],
        true,
      );
    s.draw(s.from, clip: kept);
    // The lifted corner is the removed part, mirrored across the crease.
    final mirrored = Matrix4.identity()
      ..setEntry(0, 0, 0)
      ..setEntry(0, 1, -1)
      ..setEntry(1, 0, -1)
      ..setEntry(1, 1, 0)
      ..setEntry(0, 3, crease)
      ..setEntry(1, 3, crease);
    final lifted = Path.combine(
      PathOperation.difference,
      Path()..addRect(s.page),
      kept,
    ).transform(mirrored.storage);
    s.canvas.drawShadow(lifted, const Color(0xFF000000), 10, false);
    s.draw(s.from, matrix: mirrored, clip: lifted, shade: -0.75);
  }
}
