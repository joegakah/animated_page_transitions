import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'hex_grid.dart';
import 'piece_reveal.dart';
import 'staged.dart';

/// Small hexagons flip over in a ragged sweep, glinting as they turn to show the
/// new page.
class GlitterTransition extends AnimatedTransition {
  /// Creates the transition.
  const GlitterTransition({
    this.cellRadius = 26,
    this.direction = WipeDirection.leftToRight,
    this.colors = const [],
    this.duration = const Duration(milliseconds: 1600),
  }) : assert(cellRadius > 0);

  /// Radius of each hexagon in logical pixels.
  final double cellRadius;

  /// The way the sweep travels.
  final WipeDirection direction;

  /// Colors washed over the pieces in flight, clearing as they land. May be empty.
  final List<Color> colors;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  GlitterTransition copyWith({
    double? cellRadius,
    WipeDirection? direction,
    List<Color>? colors,
    Duration? duration,
  }) {
    return GlitterTransition(
      cellRadius: cellRadius ?? this.cellRadius,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      duration: duration ?? this.duration,
    );
  }

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  ) {
    return PieceReveal(
      animation: animation,
      colors: colors,
      pieces: piecesAt,
      child: child,
    );
  }

  /// The hexagons of a page of [size] at time [t].
  List<Piece> piecesAt(Size size, double t) {
    if (t <= 0) return const [];
    final random = math.Random(9);
    final pieces = <Piece>[];
    for (final (i, center) in hexCenters(size, cellRadius).indexed) {
      final along = switch (direction) {
        WipeDirection.leftToRight => center.dx / size.width,
        WipeDirection.rightToLeft => 1 - center.dx / size.width,
        WipeDirection.topToBottom => center.dy / size.height,
        WipeDirection.bottomToTop => 1 - center.dy / size.height,
      };
      final delay = 0.45 * along.clamp(0.0, 1.0) + 0.2 * random.nextDouble();
      final p = staged(t, delay, 0.65);
      if (p <= 0) continue;
      pieces.add(
        Piece(
          Rect.fromCircle(center: center, radius: cellRadius),
          shape: hexPath(center, cellRadius + 0.7),
          // Turns about its upright axis, from edge-on to face-on.
          scaleX: math.sin(p * math.pi / 2),
          flash: 0.8 * math.sin(p * math.pi),
          tint: 1 - p,
          hue: i * 7,
        ),
      );
    }
    return pieces;
  }
}
