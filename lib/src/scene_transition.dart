import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'animated_transition.dart';
import 'outgoing_page.dart';
import 'scene.dart';
import 'transitions/color_wipe_transition.dart';

/// Base class for transitions that move both the old page and the new one.
///
/// Both pages are captured as pictures and [paint] draws each frame from them.
/// Extend it to add an effect. Once the transition is over, the live page is
/// shown. Popping plays it backwards.
abstract class SceneTransition extends AnimatedTransition {
  /// Creates a scene transition.
  const SceneTransition({
    required this.duration,
    this.direction = WipeDirection.leftToRight,
    this.colors = const [],
    this.backdrop = const Color(0xFF111111),
  });

  @override
  final Duration duration;

  /// The way the effect travels. Some effects have no direction.
  final WipeDirection direction;

  /// Colors washed over the pages while they move: the first over the new page
  /// and the last over the old one. May be empty.
  final List<Color> colors;

  /// Color seen where neither page covers the screen.
  final Color backdrop;

  /// Returns a copy with the given fields replaced.
  SceneTransition copyWith({
    Duration? duration,
    WipeDirection? direction,
    List<Color>? colors,
    Color? backdrop,
  });

  /// Draws the frame at `scene.t`.
  void paint(Scene scene);

  @override
  bool get needsOutgoingPage => true;

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Offset? origin,
    Widget child,
  ) {
    return _SceneView(
      transition: this,
      animation: animation,
      origin: origin,
      outgoing: OutgoingPageScope.of(context),
      child: child,
    );
  }
}

class _SceneView extends StatefulWidget {
  const _SceneView({
    required this.transition,
    required this.animation,
    required this.origin,
    required this.outgoing,
    required this.child,
  });

  final SceneTransition transition;
  final Animation<double> animation;
  final Offset? origin;
  final OutgoingPage? outgoing;
  final Widget child;

  @override
  State<_SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<_SceneView> {
  final _controller = SnapshotController();
  late _ScenePainter _painter = _ScenePainter(widget);

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
    _onStatus(widget.animation.status);
  }

  @override
  void didUpdateWidget(_SceneView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
      _onStatus(widget.animation.status);
    }
    final old = _painter;
    _painter = _ScenePainter(widget);
    // Disposed after the frame, once SnapshotWidget has let go of it.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onStatus(AnimationStatus status) {
    _controller.allowSnapshotting = status != AnimationStatus.completed;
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

class _ScenePainter extends SnapshotPainter {
  _ScenePainter(this.view) {
    view.animation.addListener(notifyListeners);
  }

  final _SceneView view;

  @override
  void dispose() {
    view.animation.removeListener(notifyListeners);
    super.dispose();
  }

  // Used when there is no snapshot.
  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) {
    if (!view.animation.isDismissed) painter(context, offset);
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
    if (view.animation.isDismissed || size.isEmpty) return;
    final from = view.outgoing?.image;
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..clipRect(Offset.zero & size);
    // Without a picture of the old page it is still on screen underneath.
    if (from != null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = view.transition.backdrop,
      );
    }
    view.transition.paint(
      Scene(
        canvas: canvas,
        size: size,
        t: view.animation.value.clamp(0.0, 1.0),
        from: from,
        to: image,
        direction: view.transition.direction,
        colors: view.transition.colors,
        origin: view.origin,
      ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter oldPainter) => true;
}
