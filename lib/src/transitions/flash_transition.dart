import 'package:flutter/widgets.dart';

import '../scene.dart';
import '../scene_transition.dart';
import 'color_wipe_transition.dart';

/// A burst of light, behind which the page changes.
class FlashTransition extends SceneTransition {
  /// Creates the transition.
  const FlashTransition({
    super.duration = const Duration(milliseconds: 900),
    super.direction,
    super.colors,
    super.backdrop,
  });

  @override
  FlashTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  }) {
    return FlashTransition(
      duration: duration ?? this.duration,
      direction: direction ?? this.direction,
      colors: colors ?? this.colors,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  void paint(Scene s) {
    final swapped = s.t >= 0.35;
    s.draw(swapped ? s.to : s.from);
    final light = s.t < 0.35 ? s.t / 0.35 : 1 - s.phase(0.35, 1);
    final color = s.colors.isEmpty ? const Color(0xFFFFFFFF) : s.colors.first;
    s.canvas.drawRect(
      s.page,
      Paint()..color = color.withValues(alpha: light.clamp(0.0, 1.0)),
    );
  }
}
