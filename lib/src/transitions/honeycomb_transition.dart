import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'hex_grid.dart';
import 'piece_reveal.dart';
import 'staged.dart';

/// Hexagons of the new page spin into place, spreading out from the tap, or from
/// the center.
class HoneycombTransition extends AnimatedTransition {
  /// Creates the transition.
  const HoneycombTransition({
    this.cellRadius = 52,
    this.backdrop = const Color(0xFF111111),
    this.colors = const [],
    this.duration = const Duration(milliseconds: 1400),
  }) : assert(cellRadius > 0);

  /// Radius of each hexagon in logical pixels.
  final double cellRadius;

  /// Color behind the flying pieces. Transparent keeps the old page.
  final Color backdrop;

  /// Colors washed over the pieces in flight, clearing as they land. May be empty.
  final List<Color> colors;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  HoneycombTransition copyWith({
    double? cellRadius,
    Color? backdrop,
    List<Color>? colors,
    Duration? duration,
  }) {
    return HoneycombTransition(
      cellRadius: cellRadius ?? this.cellRadius,
      backdrop: backdrop ?? this.backdrop,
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
      pieces: (size, t) => piecesAt(size, t, origin),
      backdrop: backdrop,
      child: child,
    );
  }

  /// The hexagons of a page of [size] at time [t], spreading from [origin].
  List<Piece> piecesAt(Size size, double t, [Offset? origin]) {
    if (t <= 0) return const [];
    final from = origin ?? size.center(Offset.zero);
    final centers = hexCenters(size, cellRadius);
    var farthest = 1.0;
    for (final center in centers) {
      farthest = math.max(farthest, (center - from).distance);
    }
    final pieces = <Piece>[];
    for (final (i, center) in centers.indexed) {
      final delay = 0.55 * (center - from).distance / farthest;
      final p = Curves.easeOutCubic.transform(staged(t, delay, 0.55));
      if (p <= 0) continue;
      pieces.add(
        Piece(
          Rect.fromCircle(center: center, radius: cellRadius),
          // Slightly oversize, to hide the seams between neighbors.
          shape: hexPath(center, cellRadius + 0.7),
          angle: (1 - p) * -math.pi / 3,
          scaleX: p,
          scaleY: p,
          tint: 1 - p,
          hue: i,
        ),
      );
    }
    return pieces;
  }
}
