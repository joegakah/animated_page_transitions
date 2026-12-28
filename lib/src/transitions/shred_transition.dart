import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'piece_reveal.dart';
import 'staged.dart';

/// The new page arrives as thin shreds, alternately from above and below. On pop
/// it is shredded away.
class ShredTransition extends AnimatedTransition {
  /// Creates the transition.
  const ShredTransition({
    this.strips = 28,
    this.backdrop = const Color(0xFF111111),
    this.colors = const [],
    this.duration = const Duration(milliseconds: 1400),
  }) : assert(strips > 0);

  /// Number of shreds across the screen.
  final int strips;

  /// Color behind the flying pieces. Transparent keeps the old page.
  final Color backdrop;

  /// Colors washed over the pieces in flight, clearing as they land. May be empty.
  final List<Color> colors;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  ShredTransition copyWith({
    int? strips,
    Color? backdrop,
    List<Color>? colors,
    Duration? duration,
  }) {
    return ShredTransition(
      strips: strips ?? this.strips,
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

  /// The shreds of a page of [size] at time [t].
  List<Piece> piecesAt(Size size, double t) {
    if (t <= 0) return const [];
    final random = math.Random(13);
    final width = size.width / strips;
    final pieces = <Piece>[];
    for (var i = 0; i < strips; i++) {
      final delay = 0.35 * random.nextDouble();
      final tilt = random.nextDouble() - 0.5;
      final p = Curves.easeOutCubic.transform(staged(t, delay, 0.35));
      if (p <= 0) continue;
      final away = 1 - p;
      pieces.add(
        Piece(
          Rect.fromLTWH(i * width, 0, width, size.height).inflate(0.4),
          offset: Offset(
            tilt * width * 3 * away,
            size.height * 1.3 * away * (i.isEven ? -1 : 1),
          ),
          angle: tilt * 0.3 * away,
          // Narrow while loose, so the gaps between shreds show.
          scaleX: 0.45 + 0.55 * p * p,
          tint: away,
          hue: i,
        ),
      );
    }
    return pieces;
  }
}
