import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'pattern_reveal.dart';
import 'staged.dart';

/// Squares wipe the new page in, sweeping across the screen. Every other square
/// follows a beat later, like a chequerboard.
class CheckerboardTransition extends AnimatedTransition {
  /// Creates the transition.
  const CheckerboardTransition({
    this.columns = 8,
    this.direction = WipeDirection.leftToRight,
    this.duration = const Duration(milliseconds: 1100),
  }) : assert(columns > 0);

  /// Number of squares across the screen.
  final int columns;

  /// The way the sweep and each square wipe travel.
  final WipeDirection direction;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  CheckerboardTransition copyWith({
    int? columns,
    WipeDirection? direction,
    Duration? duration,
  }) {
    return CheckerboardTransition(
      columns: columns ?? this.columns,
      direction: direction ?? this.direction,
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
    return PatternReveal(
      animation: animation,
      pathOf: pathAt,
      child: child,
    );
  }

  /// The part of a page of [size] that shows at time [t].
  Path pathAt(Size size, double t) {
    final side = size.width / columns;
    final rows = (size.height / side).ceil();
    final path = Path();
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final cell = Rect.fromLTWH(col * side, row * side, side, side);
        // How far along the sweep this square is, 0 to 1.
        final along = switch (direction) {
          WipeDirection.leftToRight => cell.left / size.width,
          WipeDirection.rightToLeft => 1 - cell.right / size.width,
          WipeDirection.topToBottom => cell.top / size.height,
          WipeDirection.bottomToTop => 1 - cell.bottom / size.height,
        };
        final delay =
            0.2 * along.clamp(0.0, 1.0) + ((row + col).isOdd ? 0.4 : 0);
        final p = staged(t, delay, 0.6);
        if (p <= 0) continue;
        path.addRect(
          switch (direction) {
            WipeDirection.leftToRight =>
              Rect.fromLTWH(cell.left, cell.top, side * p, side),
            WipeDirection.rightToLeft => Rect.fromLTRB(
                cell.right - side * p, cell.top, cell.right, cell.bottom),
            WipeDirection.topToBottom =>
              Rect.fromLTWH(cell.left, cell.top, side, side * p),
            WipeDirection.bottomToTop => Rect.fromLTRB(
                cell.left, cell.bottom - side * p, cell.right, cell.bottom),
          },
        );
      }
    }
    return path;
  }
}
