import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'transitions/color_wipe_transition.dart';

/// One frame of a transition that draws pictures of both pages.
///
/// All positions are in the logical pixels of the page.
class Scene {
  /// Creates a frame.
  Scene({
    required this.canvas,
    required this.size,
    required this.t,
    required this.from,
    required this.to,
    required this.direction,
    required this.colors,
    this.origin,
  });

  /// Where to draw.
  final Canvas canvas;

  /// Size of the page.
  final Size size;

  /// Progress from 0, the old page, to 1, the new one.
  final double t;

  /// The page being left. Null if there is no picture of it.
  final ui.Image? from;

  /// The page being opened.
  final ui.Image to;

  /// The way the effect travels.
  final WipeDirection direction;

  /// Colors washed over the pages while they move. May be empty.
  final List<Color> colors;

  /// Where the user started the transition, or null.
  final Offset? origin;

  /// Width of the page.
  double get width => size.width;

  /// Height of the page.
  double get height => size.height;

  /// The whole page.
  Rect get page => Offset.zero & size;

  /// Whether [direction] is left or right.
  bool get horizontal =>
      direction == WipeDirection.leftToRight ||
      direction == WipeDirection.rightToLeft;

  /// 1 when travelling right or down, -1 when left or up.
  double get sign => direction == WipeDirection.leftToRight ||
          direction == WipeDirection.topToBottom
      ? 1
      : -1;

  /// Length of the page along [direction].
  double get extent => horizontal ? width : height;

  /// A movement of [distance] along [direction].
  Offset along(double distance) =>
      horizontal ? Offset(sign * distance, 0) : Offset(0, sign * distance);

  /// [t] rescaled so that [start] to [end] becomes 0 to 1.
  double phase(double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  /// Smooth start and finish for [value].
  static double ease(double value) =>
      Curves.easeInOutCubic.transform(value.clamp(0.0, 1.0));

  // The color wash on a page: the new one clears as it arrives, the old one
  // fills as it leaves.
  Color? _wash(ui.Image image) {
    if (colors.isEmpty) return null;
    final incoming = identical(image, to);
    final strength = 0.7 * (incoming ? 1 - t : t).clamp(0.0, 1.0);
    final color = incoming ? colors.first : colors.last;
    return color.withValues(alpha: color.a * strength);
  }

  Rect _source(ui.Image image, Rect rect) {
    final x = image.width / width;
    final y = image.height / height;
    return Rect.fromLTRB(
      rect.left * x,
      rect.top * y,
      rect.right * x,
      rect.bottom * y,
    );
  }

  /// Draws [image], or the [part] of it.
  ///
  /// The page is moved by [offset], and turned and scaled about [pivot], which
  /// is the middle of [part] by default. [clip] is fixed on screen. [matrix]
  /// replaces [angle] and the scales for 3D effects. [shade] darkens from 0 to
  /// 1, and a negative value lightens.
  void draw(
    ui.Image? image, {
    Rect? part,
    Offset offset = Offset.zero,
    Offset? pivot,
    double angle = 0,
    double scale = 1,
    double scaleX = 1,
    double scaleY = 1,
    double opacity = 1,
    double shade = 0,
    Path? clip,
    Matrix4? matrix,
  }) {
    if (image == null || opacity <= 0) return;
    final rect = (part ?? page).intersect(page);
    if (rect.isEmpty) return;
    final center = pivot ?? rect.center;

    canvas.save();
    if (clip != null) canvas.clipPath(clip);
    if (matrix != null) {
      canvas.transform(matrix.storage);
    } else {
      canvas
        ..translate(center.dx + offset.dx, center.dy + offset.dy)
        ..rotate(angle)
        ..scale(scale * scaleX, scale * scaleY)
        ..translate(-center.dx, -center.dy);
    }
    canvas.drawImageRect(
      image,
      _source(image, rect),
      rect,
      Paint()
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0)),
    );
    final wash = _wash(image);
    if (wash != null) {
      canvas.drawRect(rect, Paint()..color = wash);
    }
    if (shade != 0) {
      canvas.drawRect(
        rect,
        Paint()
          ..color =
              (shade > 0 ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
                  .withValues(alpha: (shade.abs() * opacity).clamp(0.0, 1.0)),
      );
    }
    canvas.restore();
  }

  /// A 3D placement of a page in perspective.
  ///
  /// The page turns by [turnX] and [turnY] about [pivot], set back [depth]
  /// behind the page, and then moves by [x], [y] and [z]. Positive z is away
  /// from the viewer.
  Matrix4 place({
    Offset? pivot,
    double depth = 0,
    double turnX = 0,
    double turnY = 0,
    double x = 0,
    double y = 0,
    double z = 0,
  }) {
    final center = page.center;
    final about = pivot ?? center;
    final perspective = Matrix4.identity()
      ..setEntry(3, 2, 1 / (2.5 * math.max(width, height)));
    return Matrix4.translationValues(center.dx, center.dy, 0) *
        perspective *
        Matrix4.translationValues(
          about.dx - center.dx + x,
          about.dy - center.dy + y,
          depth + z,
        ) *
        Matrix4.rotationX(turnX) *
        Matrix4.rotationY(turnY) *
        Matrix4.translationValues(-about.dx, -about.dy, -depth) as Matrix4;
  }

  /// Draws [image] as a sheet that can bend.
  ///
  /// The [part] of the page is split into [columns] by [rows]. [point] says
  /// where each corner goes, given its position from 0 to 1 across the part.
  /// [shade] darkens a corner from 0 to 1.
  void sheet(
    ui.Image? image, {
    required Offset Function(double u, double v) point,
    double Function(double u, double v)? shade,
    Rect? part,
    int columns = 24,
    int rows = 24,
  }) {
    if (image == null) return;
    final rect = part ?? page;
    final scaleX = image.width / width;
    final scaleY = image.height / height;
    final positions = <Offset>[];
    final texture = <Offset>[];
    final tones = <Color>[];
    final indices = <int>[];

    for (var j = 0; j <= rows; j++) {
      final v = j / rows;
      for (var i = 0; i <= columns; i++) {
        final u = i / columns;
        positions.add(point(u, v));
        texture.add(
          Offset(
            (rect.left + rect.width * u) * scaleX,
            (rect.top + rect.height * v) * scaleY,
          ),
        );
        final dark = (shade?.call(u, v) ?? 0).clamp(0.0, 1.0);
        final level = (255 * (1 - dark)).round();
        tones.add(Color.fromARGB(255, level, level, level));
      }
    }
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < columns; i++) {
        final a = j * (columns + 1) + i;
        final b = a + columns + 1;
        indices.addAll([a, a + 1, b, a + 1, b + 1, b]);
      }
    }

    final shader = ui.ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      Float64List.fromList(Matrix4.identity().storage),
      filterQuality: FilterQuality.low,
    );
    final vertices = ui.Vertices(
      VertexMode.triangles,
      positions,
      textureCoordinates: texture,
      colors: tones,
      indices: indices,
    );
    final paint = Paint()..shader = shader;
    canvas.drawVertices(vertices, BlendMode.modulate, paint);
    final wash = _wash(image);
    if (wash != null) {
      canvas.drawVertices(
        ui.Vertices(VertexMode.triangles, positions, indices: indices),
        BlendMode.srcOver,
        Paint()..color = wash,
      );
    }
    vertices.dispose();
    // The shader is left to the garbage collector: on the web, disposing it
    // also disposes the image it was made from.
  }

  /// Draws the triangle [source] of [image] onto [target].
  void triangle(
    ui.Image? image,
    List<Offset> source,
    List<Offset> target, {
    double shade = 0,
  }) {
    if (image == null) return;
    final scaleX = image.width / width;
    final scaleY = image.height / height;
    final level = (255 * (1 - shade.clamp(0.0, 1.0))).round();
    final shader = ui.ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      Float64List.fromList(Matrix4.identity().storage),
      filterQuality: FilterQuality.low,
    );
    final vertices = ui.Vertices(
      VertexMode.triangles,
      target,
      textureCoordinates: [
        for (final p in source) Offset(p.dx * scaleX, p.dy * scaleY),
      ],
      colors: List.filled(3, Color.fromARGB(255, level, level, level)),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()..shader = shader,
    );
    final wash = _wash(image);
    if (wash != null) {
      canvas.drawPath(
        Path()..addPolygon(target, true),
        Paint()..color = wash,
      );
    }
    vertices.dispose();
    // The shader is left to the garbage collector: on the web, disposing it
    // also disposes the image it was made from.
  }
}
