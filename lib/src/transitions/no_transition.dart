import 'package:flutter/material.dart';

import '../animated_transition.dart';

/// No animation: the new page is simply there.
class NoTransition extends AnimatedTransition {
  /// Creates the transition.
  const NoTransition();

  @override
  Duration get duration => Duration.zero;

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  ) {
    return child;
  }
}
