import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'color_wipe_transition.dart';
import 'liquid_layers.dart';

/// The new page opens up in parallel slats, like window blinds.
class BlindsTransition extends AnimatedTransition {
  /// Creates the transition.
  const BlindsTransition({
    this.slats = 8,
    this.direction = WipeDirection.leftToRight,
    this.colors = const [],
    this.stagger = 0.12,
    this.duration = const Duration(milliseconds: 900),
  }) : assert(slats > 0);

  /// Number of slats.
  final int slats;

  /// The way each slat opens. Left or right gives upright slats.
  final WipeDirection direction;

  /// Colors that run through the pattern ahead of the page. May be empty.
  final List<Color> colors;

  /// Delay between color layers, as a fraction of [duration].
  final double stagger;

  /// Speed of push and pop.
  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  BlindsTransition copyWith({
    int? slats,
    WipeDirection? direction,
    List<Color>? colors,
    double? stagger,
    Duration? duration,
  }) {
    return BlindsTransition(
      slats: slats ?? this.slats,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      stagger: stagger ?? this.stagger,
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
    return LiquidLayers(
      animation: animation,
      colors: colors,
      curve: Curves.linear,
      stagger: stagger,
      shapeOf: (size, progress, index) => pathAt(size, progress),
      child: child,
    );
  }

  /// The part of a page of [size] that shows at time [t].
  Path pathAt(Size size, double t) {
    final open = Curves.easeInOut.transform(t.clamp(0.0, 1.0));
    final upright = direction == WipeDirection.leftToRight ||
        direction == WipeDirection.rightToLeft;
    final step = (upright ? size.width : size.height) / slats;
    final shown = step * open;
    final fromEnd = direction == WipeDirection.rightToLeft ||
        direction == WipeDirection.bottomToTop;
    final path = Path();
    if (shown <= 0) return path;
    for (var i = 0; i < slats; i++) {
      final start = i * step + (fromEnd ? step - shown : 0);
      path.addRect(
        upright
            ? Rect.fromLTWH(start, 0, shown, size.height)
            : Rect.fromLTWH(0, start, size.width, shown),
      );
    }
    return path;
  }
}
