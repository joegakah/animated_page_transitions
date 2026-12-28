import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Holds a picture of the page being left, for transitions that move it.
class OutgoingPage {
  /// The latest picture, or null if none has been taken.
  ui.Image? image;

  /// Wraps the page below a route, to take its picture while it is animating.
  /// Suitable for `ModalRoute.delegatedTransition`.
  Widget delegate(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) {
    return PageCapture(
      outgoing: this,
      animation: secondaryAnimation,
      child: child ?? const SizedBox.shrink(),
    );
  }

  /// Releases the picture.
  void dispose() {
    image?.dispose();
    image = null;
  }
}

/// Gives the transition on top access to the page being left.
class OutgoingPageScope extends InheritedWidget {
  /// Creates the scope.
  const OutgoingPageScope({
    super.key,
    required this.outgoing,
    required super.child,
  });

  /// The page being left.
  final OutgoingPage outgoing;

  /// The nearest page being left, or null.
  static OutgoingPage? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OutgoingPageScope>()?.outgoing;

  @override
  bool updateShouldNotify(OutgoingPageScope oldWidget) =>
      outgoing != oldWidget.outgoing;
}

/// Keeps a picture of [child] in [outgoing] while [animation] runs, and leaves
/// the drawing of it to the transition on top.
class PageCapture extends StatefulWidget {
  /// Creates a capture.
  const PageCapture({
    super.key,
    required this.outgoing,
    required this.animation,
    required this.child,
  });

  /// Where the picture goes.
  final OutgoingPage outgoing;

  /// The transition that is moving this page.
  final Animation<double> animation;

  /// The page being left.
  final Widget child;

  @override
  State<PageCapture> createState() => _PageCaptureState();
}

class _PageCaptureState extends State<PageCapture> {
  final _controller = SnapshotController();
  late final _painter = _CapturePainter(widget.outgoing);

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
    _onStatus(widget.animation.status);
  }

  @override
  void didUpdateWidget(PageCapture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
      _onStatus(widget.animation.status);
    }
  }

  void _onStatus(AnimationStatus status) {
    _controller.allowSnapshotting =
        status == AnimationStatus.forward || status == AnimationStatus.reverse;
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    _controller.dispose();
    _painter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SnapshotWidget(
      controller: _controller,
      painter: _painter,
      autoresize: true,
      mode: SnapshotMode.permissive,
      child: widget.child,
    );
  }
}

class _CapturePainter extends SnapshotPainter {
  _CapturePainter(this.outgoing);

  final OutgoingPage outgoing;

  // The snapshot last copied. Compared by identity, because `isCloneOf` fails
  // on the web renderer.
  ui.Image? _copied;

  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) {
    painter(context, offset);
  }

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    if (identical(_copied, image) && outgoing.image != null) return;
    _copied = image;
    outgoing.image?.dispose();
    outgoing.image = image.clone();
  }

  @override
  bool shouldRepaint(_CapturePainter oldPainter) => false;
}
