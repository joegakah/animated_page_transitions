import 'package:flutter/material.dart';

/// Base class for every page transition in this package.
///
/// Extend it to add a new animation.
@immutable
abstract class AnimatedTransition {
  /// Allows subclasses to be const.
  const AnimatedTransition();

  /// Length of the transition, both push and pop.
  Duration get duration;

  /// Whether the transition also moves the page being left, and so needs a
  /// picture of it.
  bool get needsOutgoingPage => false;

  /// Animates [child], the new page, as [animation] goes from 0 to 1.
  ///
  /// [origin] is where the user started the transition, or null. Keep the
  /// widget tree the same shape for every value so that page state survives.
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  );
}
