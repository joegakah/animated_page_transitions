import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../animated_transition.dart';
import 'splash_frames.dart';

// The drawn frames plus one empty frame, so the screen is clear at the end.
const _frames = splashFrameCount + 1;

// The new page is swapped in on this frame, while water hides the whole screen.
const _swapFrame = 19;

/// A cartoon wave that rushes in from the right, throws up foam, floods the
/// screen and drains away to reveal the new page.
///
/// It plays hand-drawn frames as vector shapes, at about 15 a second. The
/// artwork is 16:9 and is scaled to cover the screen.
class SplashTransition extends AnimatedTransition {
  /// Creates a splash transition.
  const SplashTransition({
    this.foamColor = const Color(0xFFD6F5F6),
    this.shadeColor = const Color(0xFF70D6D8),
    this.waterColor = const Color(0xFF3C7F96),
    this.deepColor = const Color(0xFF13667B),
    this.duration = const Duration(milliseconds: 2800),
  });

  /// Color of the foam.
  final Color foamColor;

  /// Color of the shaded side of the foam.
  final Color shadeColor;

  /// Color of the body of water.
  final Color waterColor;

  /// Color of the streaks and shadows in the water.
  final Color deepColor;

  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  SplashTransition copyWith({
    Color? foamColor,
    Color? shadeColor,
    Color? waterColor,
    Color? deepColor,
    Duration? duration,
  }) {
    return SplashTransition(
      foamColor: foamColor ?? this.foamColor,
      shadeColor: shadeColor ?? this.shadeColor,
      waterColor: waterColor ?? this.waterColor,
      deepColor: deepColor ?? this.deepColor,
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
    // `origin` is ignored: the wave always comes from the right.
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final frame = splashFrameAt(t);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _RevealClipper(revealed: t * _frames >= _swapFrame),
              clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
              child: child,
            ),
            IgnorePointer(
              child: CustomPaint(painter: _SplashPainter(this, frame)),
            ),
          ],
        );
      },
    );
  }
}

/// The drawn frame shown at time [t] (0 to 1), or null if the screen is clear.
int? splashFrameAt(double t) {
  if (t <= 0 || t >= 1) return null;
  final frame = (t * _frames).floor();
  return frame < splashFrameCount ? frame : null;
}

// Every frame as its four layers, back to front, in artwork coordinates.
final List<List<Path>> _art = _decode();

List<List<Path>> _decode() {
  final data = ByteData.sublistView(base64Decode(splashData));
  var at = 0;
  int next() {
    final value = data.getUint16(at, Endian.little);
    at += 2;
    return value;
  }

  Path layer() {
    // Outlines inside an outline are holes.
    final path = Path()..fillType = PathFillType.evenOdd;
    for (var shapes = next(); shapes > 0; shapes--) {
      final points = [
        for (var i = next(); i > 0; i--)
          Offset(next().toDouble(), next().toDouble()),
      ];
      path.addPolygon(points, true);
    }
    return path;
  }

  return [
    for (var f = 0; f < splashFrameCount; f++)
      [for (var i = 0; i < 4; i++) layer()],
  ];
}

/// The layers of [frame] placed on a screen of [size], back to front: the whole
/// silhouette, then the water, shade and foam on top of it.
///
/// The artwork covers the screen. Where that crops the sides, as on a phone held
/// upright, the view starts on the incoming splash and eases to the center.
List<Path> splashLayers(Size size, int frame) {
  final scale = math.max(
    size.width / splashArtWidth,
    size.height / splashArtHeight,
  );
  final width = splashArtWidth * scale;
  final height = splashArtHeight * scale;

  var x = (size.width - width) / 2;
  // How closely the view follows the splash: fully at first, not from frame 12.
  final follow = ((12 - frame) / 6).clamp(0.0, 1.0);
  if (follow > 0) {
    final focus = _art[frame][0].getBounds().center.dx;
    final onSplash =
        (size.width / 2 - focus * scale).clamp(size.width - width, 0.0);
    x += (onSplash - x) * follow;
  }

  final matrix = Matrix4.identity()
    ..setEntry(0, 0, scale)
    ..setEntry(1, 1, scale)
    ..setEntry(0, 3, x)
    ..setEntry(1, 3, (size.height - height) / 2);
  return [for (final path in _art[frame]) path.transform(matrix.storage)];
}

class _RevealClipper extends CustomClipper<Path> {
  const _RevealClipper({required this.revealed});

  final bool revealed;

  @override
  Path getClip(Size size) =>
      revealed ? (Path()..addRect(Offset.zero & size)) : Path();

  @override
  bool shouldReclip(_RevealClipper oldClipper) =>
      revealed != oldClipper.revealed;
}

class _SplashPainter extends CustomPainter {
  const _SplashPainter(this.splash, this.frame);

  final SplashTransition splash;
  final int? frame;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = this.frame;
    if (frame == null || size.isEmpty) return;

    final colors = [
      splash.deepColor,
      splash.waterColor,
      splash.shadeColor,
      splash.foamColor,
    ];
    final layers = splashLayers(size, frame);
    // The artwork overhangs the screen when its shape differs.
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < layers.length; i++) {
      canvas.drawPath(layers[i], Paint()..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(_SplashPainter oldDelegate) =>
      frame != oldDelegate.frame || splash != oldDelegate.splash;
}
