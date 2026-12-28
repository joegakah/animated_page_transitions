import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// The old page folds into a paper plane and flies off.
class AeroplaneTransition extends SceneTransition {
  /// Creates the transition.
  const AeroplaneTransition({
    super.duration = const Duration(milliseconds: 2000),
    super.direction,
    super.colors,
    super.backdrop,
  });

  static const _plane = [
    Offset(-0.45, -0.2),
    Offset(-0.05, -0.08),
    Offset(0.48, -0.06),
    Offset(-0.02, 0.02),
    Offset(-0.3, 0.2),
    Offset(-0.18, 0.04),
    Offset(-0.42, 0.04),
    Offset(-0.25, -0.05),
  ];

  // The page as eight triangles, fanned around its middle.
  static const _page = [
    Offset(0, 0),
    Offset(0.5, 0),
    Offset(1, 0),
    Offset(1, 0.5),
    Offset(1, 1),
    Offset(0.5, 1),
    Offset(0, 1),
    Offset(0, 0.5),
  ];

  // Draws the old page folded by [fold] toward [shape], then flown to [at].
  void _folded(
    Scene s,
    List<Offset> shape,
    Offset middle, {
    required double fold,
    required Offset at,
    required double scale,
    double angle = 0,
    double flap = 0,
  }) {
    final unit = s.size.shortestSide;
    Offset place(Offset flat, Offset folded) {
      final start = Offset(flat.dx * s.width, flat.dy * s.height);
      final end = s.page.center + folded * unit;
      final point = Offset.lerp(start, end, fold)! - s.page.center;
      return s.page.center +
          at +
          Offset(
                point.dx * math.cos(angle) - point.dy * math.sin(angle),
                point.dx * math.sin(angle) + point.dy * math.cos(angle),
              ) *
              scale;
    }

    for (var i = 0; i < 8; i++) {
      final j = (i + 1) % 8;
      // Wing tips beat up and down.
      Offset beat(int k) => shape[k] + Offset(0, k.isEven ? flap * fold : 0);
      s.triangle(
        s.from,
        [
          s.page.center,
          Offset(_page[i].dx * s.width, _page[i].dy * s.height),
          Offset(_page[j].dx * s.width, _page[j].dy * s.height),
        ],
        [
          place(const Offset(0.5, 0.5), middle),
          place(_page[i], beat(i)),
          place(_page[j], beat(j)),
        ],
        shade: fold * (i.isEven ? 0.08 : 0.3),
      );
    }
  }

  @override
  AeroplaneTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return AeroplaneTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    s.draw(s.to);
    final fold = Scene.ease(s.phase(0, 0.45));
    final fly = Curves.easeInCubic.transform(s.phase(0.4, 1));
    _folded(
      s,
      _plane,
      const Offset(-0.05, 0.02),
      fold: fold,
      at: Offset(
        s.width * 1.1 * fly,
        -s.height * 0.6 * fly + math.sin(fly * math.pi * 2) * 30,
      ),
      scale: 1 - 0.55 * fly,
      angle: -0.3 * math.sin(fly * math.pi),
    );
  }
}
