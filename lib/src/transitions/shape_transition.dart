import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The new page opens in a circle that grows from the tap.
class ShapeTransition extends SceneTransition {
  /// Creates the transition.
  const ShapeTransition({
    super.duration = const Duration(milliseconds: 800),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  ShapeTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return ShapeTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.from);
    final from = s.origin ?? s.page.center;
    final reach = [
      s.page.topLeft,
      s.page.topRight,
      s.page.bottomLeft,
      s.page.bottomRight,
    ].map((corner) => (corner - from).distance).reduce(math.max);
    final circle = Rect.fromCircle(
      center: from,
      radius: reach * Scene.ease(s.t),
    );
    s.draw(s.to, clip: Path()..addOval(circle));
  }
}
