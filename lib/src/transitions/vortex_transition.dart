import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'piece_reveal.dart';
import 'staged.dart';

/// The new page swirls in as a cloud of small tiles that spiral into place.
class VortexTransition extends AnimatedTransition {
  /// Creates the transition.
  const VortexTransition({
    this.tileSize = 34,
    this.direction = WipeDirection.leftToRight,
    this.backdrop = const Color(0xFF111111),
    this.colors = const [],
    this.duration = const Duration(milliseconds: 1800),
  }) : assert(tileSize > 0);

  /// Side of each tile in logical pixels.
  final double tileSize;

  /// The side that settles first is the far one in this direction.
  final WipeDirection direction;

  /// Color behind the flying pieces. Transparent keeps the old page.
  final Color backdrop;

  /// Colors washed over the pieces in flight, clearing as they land. May be empty.
  final List<Color> colors;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  VortexTransition copyWith({
    double? tileSize,
    WipeDirection? direction,
    Color? backdrop,
    List<Color>? colors,
    Duration? duration,
  }) {
    return VortexTransition(
      tileSize: tileSize ?? this.tileSize,
      direction: direction ?? this.direction,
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
      pieces: piecesAt,
      backdrop: backdrop,
      child: child,
    );
  }

  /// The tiles of a page of [size] at time [t].
  List<Piece> piecesAt(Size size, double t) {
    if (t <= 0) return const [];
    final random = math.Random(3);
    final middle = size.center(Offset.zero);
    final pieces = <Piece>[];
    var index = 0;
    for (var y = 0.0; y < size.height; y += tileSize) {
      for (var x = 0.0; x < size.width; x += tileSize) {
        final rect = Rect.fromLTWH(x, y, tileSize, tileSize);
        final along = switch (direction) {
          WipeDirection.leftToRight => 1 - x / size.width,
          WipeDirection.rightToLeft => x / size.width,
          WipeDirection.topToBottom => 1 - y / size.height,
          WipeDirection.bottomToTop => y / size.height,
        };
        final delay = 0.35 * along.clamp(0.0, 1.0) + 0.15 * random.nextDouble();
        final hue = index++;
        final turns = 0.6 + 0.8 * random.nextDouble();
        final reach = 0.3 + 0.7 * random.nextDouble();
        final p = Curves.easeInOutCubic.transform(staged(t, delay, 0.5));
        if (p <= 0) continue;

        // Each tile circles the middle of the screen, closing in on its place.
        final home = rect.center - middle;
        final away = 1 - p;
        final radius = home.distance + size.shortestSide * 0.6 * reach * away;
        final angle = home.direction - 2 * math.pi * turns * away;
        final scale = math.min(1.0, p * 3);
        pieces.add(
          Piece(
            // A little overlap hides the seams between settled tiles.
            rect.inflate(0.4),
            offset: Offset.fromDirection(angle, radius) - home,
            angle: -2 * math.pi * away * turns,
            scaleX: scale,
            scaleY: scale,
            tint: away,
            hue: hue,
          ),
        );
      }
    }
    return pieces;
  }
}
