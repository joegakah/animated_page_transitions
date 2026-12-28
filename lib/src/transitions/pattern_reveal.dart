import 'package:flutter/material.dart';

/// Reveals [child] through the area given by [pathOf].
///
/// The page does not move, so it stays live. The tree keeps the same shape for
/// every value, so page state survives.
class PatternReveal extends StatelessWidget {
  /// Creates a pattern reveal.
  const PatternReveal({
    super.key,
    required this.animation,
    required this.pathOf,
    required this.child,
  });

  /// The transition animation, from 0 to 1.
  final Animation<double> animation;

  /// The visible area. Empty at 0 and covering the whole size at 1.
  final Path Function(Size size, double t) pathOf;

  /// The page being revealed.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => ClipPath(
        clipper: _PatternClipper(animation.value, pathOf),
        clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
        child: child,
      ),
    );
  }
}

class _PatternClipper extends CustomClipper<Path> {
  const _PatternClipper(this.t, this.pathOf);

  final double t;
  final Path Function(Size size, double t) pathOf;

  @override
  Path getClip(Size size) =>
      t >= 1 ? (Path()..addRect(Offset.zero & size)) : pathOf(size, t);

  @override
  bool shouldReclip(_PatternClipper oldClipper) => true;
}
