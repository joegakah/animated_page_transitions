import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';

/// One moving piece of the incoming page.
class Piece {
  /// Creates a piece.
  const Piece(
    this.bounds, {
    this.shape,
    this.offset = Offset.zero,
    this.angle = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.flash = 0,
    this.tint = 0,
    this.hue = 0,
  });

  /// Where the piece sits on the finished page.
  final Rect bounds;

  /// Outline of the piece at rest, inside [bounds]. Null means [bounds].
  final Path? shape;

  /// Displacement from the resting place.
  final Offset offset;

  /// Rotation about the center of [bounds], in radians.
  final double angle;

  /// Horizontal scale about the center.
  final double scaleX;

  /// Vertical scale about the center.
  final double scaleY;

  /// Strength of a glint over the piece, 0 to 1. White unless colors are set.
  final double flash;

  /// Strength of the piece's color wash, 0 to 1. Only used with colors.
  final double tint;

  /// Which of the colors washes the piece, counted round the list.
  final int hue;
}

/// The pieces to draw at time [t]. Empty at 0.
typedef PiecesBuilder = List<Piece> Function(Size size, double t);

/// Assembles [child] from moving pieces of a snapshot of it.
///
/// While the animation runs, the page is captured as an image and drawn piece
/// by piece. Once complete, the live page is shown. Popping plays it backwards,
/// so the page breaks apart.
class PieceReveal extends StatefulWidget {
  /// Creates a piece reveal.
  const PieceReveal({
    super.key,
    required this.animation,
    required this.pieces,
    required this.child,
    this.backdrop = const Color(0x00000000),
    this.colors = const [],
  });

  /// The transition animation, from 0 to 1.
  final Animation<double> animation;

  /// Lays out the pieces.
  final PiecesBuilder pieces;

  /// Color behind the pieces, fading in as the transition starts.
  final Color backdrop;

  /// Colors washed over the pieces while they are in flight. May be empty.
  final List<Color> colors;

  /// The page being revealed.
  final Widget child;

  @override
  State<PieceReveal> createState() => _PieceRevealState();
}

class _PieceRevealState extends State<PieceReveal> {
  final _controller = SnapshotController();
  late _PiecePainter _painter = _makePainter();

  _PiecePainter _makePainter() => _PiecePainter(
        widget.animation,
        widget.pieces,
        widget.backdrop,
        widget.colors,
      );

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
    _onStatus(widget.animation.status);
  }

  @override
  void didUpdateWidget(PieceReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
      _onStatus(widget.animation.status);
    }
    final old = _painter;
    _painter = _makePainter();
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
      // Platform views cannot be captured; they are drawn without pieces.
      mode: SnapshotMode.permissive,
      child: widget.child,
    );
  }
}

class _PiecePainter extends SnapshotPainter {
  _PiecePainter(this.animation, this.pieces, this.backdrop, this.colors) {
    animation.addListener(notifyListeners);
  }

  final Animation<double> animation;
  final PiecesBuilder pieces;
  final Color backdrop;
  final List<Color> colors;

  @override
  void dispose() {
    animation.removeListener(notifyListeners);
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
    if (animation.value > 0) painter(context, offset);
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
    final t = animation.value;
    if (t <= 0 || size.isEmpty) return;

    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..clipRect(Offset.zero & size);
    if (backdrop.a > 0) {
      final fade = (t * 4).clamp(0.0, 1.0);
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = backdrop.withValues(alpha: backdrop.a * fade),
      );
    }

    final page = Offset.zero & size;
    final ratioX = sourceSize.width / size.width;
    final ratioY = sourceSize.height / size.height;
    final paint = Paint()..filterQuality = FilterQuality.low;

    for (final piece in pieces(size, t)) {
      final visible = piece.bounds.intersect(page);
      if (visible.isEmpty) continue;
      final center = piece.bounds.center;
      canvas
        ..save()
        ..translate(center.dx + piece.offset.dx, center.dy + piece.offset.dy)
        ..rotate(piece.angle)
        ..scale(piece.scaleX, piece.scaleY)
        ..translate(-center.dx, -center.dy);
      final shape = piece.shape;
      if (shape != null) canvas.clipPath(shape);
      canvas.drawImageRect(
        image,
        Rect.fromLTRB(
          visible.left * ratioX,
          visible.top * ratioY,
          visible.right * ratioX,
          visible.bottom * ratioY,
        ),
        visible,
        paint,
      );
      final color = colors.isEmpty ? null : colors[piece.hue % colors.length];
      final tint = piece.tint.clamp(0.0, 1.0);
      if (color != null && tint > 0) {
        canvas.drawRect(
          visible,
          Paint()..color = color.withValues(alpha: color.a * tint),
        );
      }
      if (piece.flash > 0) {
        canvas.drawRect(
          visible,
          Paint()
            ..color = (color ?? const Color(0xFFFFFFFF))
                .withValues(alpha: piece.flash),
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PiecePainter oldPainter) => true;
}
