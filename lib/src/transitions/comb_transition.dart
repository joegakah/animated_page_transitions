import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'piece_reveal.dart';

/// The new page slides in as interlocking strips, like the teeth of two combs,
/// from opposite sides.
class CombTransition extends AnimatedTransition {
  /// Creates the transition.
  const CombTransition({
    this.teeth = 10,
    this.direction = WipeDirection.leftToRight,
    this.colors = const [],
    this.duration = const Duration(milliseconds: 900),
  }) : assert(teeth > 0);

  /// Number of strips.
  final int teeth;

  /// The way the first strip travels. The next one travels the other way.
  final WipeDirection direction;

  /// Colors washed over the pieces in flight, clearing as they land. May be empty.
  final List<Color> colors;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  CombTransition copyWith({
    int? teeth,
    WipeDirection? direction,
    List<Color>? colors,
    Duration? duration,
  }) {
    return CombTransition(
      teeth: teeth ?? this.teeth,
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

  /// The strips of a page of [size] at time [t].
  List<Piece> piecesAt(Size size, double t) {
    if (t <= 0) return const [];
    final away = 1 - Curves.easeInOutCubic.transform(t.clamp(0.0, 1.0));
    final level = direction == WipeDirection.leftToRight ||
        direction == WipeDirection.rightToLeft;
    final step = (level ? size.height : size.width) / teeth;
    final sign = direction == WipeDirection.leftToRight ||
            direction == WipeDirection.topToBottom
        ? -1.0
        : 1.0;
    return [
      for (var i = 0; i < teeth; i++)
        Piece(
          level
              ? Rect.fromLTWH(0, i * step, size.width, step)
              : Rect.fromLTWH(i * step, 0, step, size.height),
          offset: (level ? Offset(size.width, 0) : Offset(0, size.height)) *
              (away * sign * (i.isEven ? 1 : -1)),
          tint: away,
          hue: i,
        ),
    ];
  }
}
