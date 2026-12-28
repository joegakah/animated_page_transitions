import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animated_transition.dart';

// Timeline, as fractions of the whole transition.
const _fallEnd = 0.085; // The streak reaches the bottom of the screen.
const _splashStart = 0.065;
const _splashEnd = 0.17;
const _liftStart = 0.33;

// The new page is swapped in here, while the foam hides the whole screen.
const _swap = 0.28;

/// A streak of foam drops onto the screen and bursts into big blobs that cover
/// it, then rises to reveal the new page, breaking into drips and droplets
/// that float up and vanish.
///
/// The foam is drawn flat in two tones: every blob has a light face over a
/// darker rim, which is thickest underneath.
class FoamSplashTransition extends AnimatedTransition {
  /// Creates a foam splash transition.
  const FoamSplashTransition({
    this.color = const Color(0xFF57BBB0),
    this.borderColor = const Color(0xFF136862),
    this.shadowColor = const Color(0x66000000),
    this.rim = 0.2,
    this.droplets = 60,
    this.duration = const Duration(milliseconds: 2500),
  })  : assert(rim >= 0 && rim <= 0.5),
        assert(droplets >= 0);

  /// Color of the face of each blob.
  final Color color;

  /// Solid color of the thick rim around the blobs.
  final Color borderColor;

  /// Color of the drop shadow. Fully transparent turns the shadow off.
  final Color shadowColor;

  /// Thickness of the rim, as a fraction of each blob's size, up to 0.5.
  final double rim;

  /// Number of loose droplets left behind while the foam rises.
  final int droplets;

  @override
  final Duration duration;

  /// Returns a copy with the given fields replaced.
  FoamSplashTransition copyWith({
    Color? color,
    Color? borderColor,
    Color? shadowColor,
    double? rim,
    int? droplets,
    Duration? duration,
  }) {
    return FoamSplashTransition(
      color: color ?? this.color,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      rim: rim ?? this.rim,
      droplets: droplets ?? this.droplets,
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
    // `origin` is ignored: the foam always falls from the top.
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _RevealClipper(revealed: t >= _swap),
              clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
              child: child,
            ),
            IgnorePointer(
              child: CustomPaint(painter: _FoamPainter(this, t)),
            ),
          ],
        );
      },
    );
  }
}

/// One piece of foam: its whole [outline], and the lighter [face] on top.
typedef FoamBlob = ({Path outline, Path face});

// An uneven egg shape. All blobs wind the same way, so that outlines added to
// one path fill as their union.
Path _egg(Offset center, double rx, double ry, double phase, double tilt) {
  final cosT = math.cos(tilt);
  final sinT = math.sin(tilt);
  const steps = 28;
  final points = <Offset>[];
  for (var i = 0; i < steps; i++) {
    final a = 2 * math.pi * i / steps;
    final wobble = 1 +
        0.07 * math.sin(2 * a + phase) +
        0.05 * math.sin(3 * a + 2.3 * phase);
    final x = math.cos(a) * rx * wobble;
    final y = math.sin(a) * ry * wobble;
    points.add(center + Offset(x * cosT - y * sinT, x * sinT + y * cosT));
  }
  return Path()..addPolygon(points, true);
}

// A blob with its face shrunk and pushed up, leaving the rim underneath.
FoamBlob _blob(
  Offset center,
  double rx,
  double ry,
  double phase,
  double rim, [
  double tilt = 0,
  double faceSize = 1,
]) {
  final scale = (1 - rim * 1.5) * faceSize;
  return (
    outline: _egg(center, rx, ry, phase, tilt),
    face: _egg(
      center - Offset(rx * rim * 0.3, ry * rim * 0.8),
      rx * scale,
      ry * scale,
      phase + 0.4,
      tilt,
    ),
  );
}

// The pointed streak that falls in from the top, with flecks around its tip.
List<FoamBlob> _streak(Size size, double t, double rim) {
  final fall = (t / _fallEnd).clamp(0.0, 1.0);
  final x = size.width * 0.52;
  final tip = size.height * 1.15 * fall;
  // Tall screens need a wider streak, or it looks like a needle.
  final half = math.max(size.width, size.height * 0.9) * (0.11 + 0.08 * fall);
  final top = -size.height * 0.1;

  // A narrowing blade, from [from] wide at the top down to a point.
  Path blade(double dx, double from, double end) {
    double y(double s) => top + (end - top) * s;
    return Path()
      ..moveTo(x + dx - from, top)
      ..lineTo(x + dx + from, top)
      ..quadraticBezierTo(x + dx + from * 1.1, y(0.45), x + dx * 0.3, end)
      ..quadraticBezierTo(x + dx - from * 0.5, y(0.6), x + dx - from, top)
      ..close();
  }

  final faces = Path()
    ..addPath(blade(-half * 0.25, half * 0.28, tip * 0.95), Offset.zero)
    ..addPath(blade(half * 0.55, half * 0.2, tip * 0.6), Offset.zero);

  return [
    (outline: blade(0, half, tip), face: faces),
    for (var k = 0; k < 6; k++)
      _blob(
        Offset(
          x + half * (k.isEven ? -1 : 1) * (0.25 + 0.12 * k),
          tip - size.height * 0.05 * (k % 3) + size.height * 0.04,
        ),
        size.shortestSide * 0.008 * (1 + k % 3) * math.min(1, fall * 3),
        size.shortestSide * 0.011 * (1 + k % 3) * math.min(1, fall * 3),
        k.toDouble(),
        rim,
      ),
  ];
}

/// The blobs that make up the foam at time [t] (0 to 1), back to front,
/// including [droplets] loose droplets.
///
/// Empty at 0 and 1. Covers the whole of [size] while the page is swapped.
List<FoamBlob> foamBlobs(
  Size size,
  double t, {
  int droplets = 60,
  double rim = 0.2,
}) {
  if (t <= 0 || t >= 1 || size.isEmpty) return const [];

  // A fixed seed keeps the shapes the same from frame to frame.
  final random = math.Random(7);
  double between(double a, double b) => a + (b - a) * random.nextDouble();

  final width = size.width;
  final height = size.height;
  final cell = math.max(size.shortestSide / 3.2, size.longestSide / 10);
  final columns = (width / cell).ceil();
  final rows = (height / cell).ceil();

  final impact =
      ((t - _splashStart) / (_splashEnd - _splashStart)).clamp(0.0, 1.0);
  final lift = ((t - _liftStart) / (1 - _liftStart)).clamp(0.0, 1.0);
  // Far enough to take every blob off the top.
  final travel = height + cell * 4;

  final blobs = <FoamBlob>[];

  // Loose droplets sit behind the mass, so they show as it leaves them behind.
  // The last 24 form two strings, like drips.
  final count = droplets == 0 ? 0 : droplets + 24;
  for (var k = 0; k < count; k++) {
    final inString = k >= droplets;
    final j = k - droplets;
    final x = inString
        ? width * (j.isEven ? 0.17 : 0.79) + cell * 0.12 * math.sin(j * 0.9)
        : width * ((k * 0.618034 + 0.07) % 1.0);
    final y = inString
        ? height * (0.2 + 0.8 * (j ~/ 2) / 12)
        : height * between(0.15, 1.1);
    final radius = cell *
        (inString
            ? between(0.05, 0.14)
            : 0.05 + 0.35 * math.pow(random.nextDouble(), 2));
    final born = between(0.03, 0.15);
    final life = between(0.45, 0.8);
    final climb = height * between(0.2, 0.55);
    final phase = between(0, 2 * math.pi);

    final age = (lift - born) / life;
    if (age <= 0 || age >= 1) continue;
    final shrunk = radius * math.min(1.0, age * 8) * (1 - age * age);
    blobs.add(
      _blob(
        Offset(x, y - climb * age),
        shrunk,
        shrunk * (1.5 - 0.4 * age),
        phase,
        rim,
      ),
    );
  }

  if (t < _fallEnd + 0.01) blobs.addAll(_streak(size, t, rim));

  // The mass: a jittered grid of big blobs that covers the whole screen, with
  // smaller ones scattered over it to hide the grid.
  final cells = columns * rows;
  // Fast and slow columns alternate, which opens gaps as the foam rises.
  final speeds = [
    for (var c = 0; c < columns; c++)
      c.isEven ? between(1.25, 1.7) : between(0.75, 0.95),
  ];
  final order = <FoamBlob>[];
  for (var i = 0; i < cells + cells ~/ 2; i++) {
    final base = i < cells;
    final column = i % columns;
    final target = base
        ? Offset(
            (column + 0.5 + between(-0.24, 0.24)) * width / columns,
            (i ~/ columns + 0.5 + between(-0.24, 0.24)) * height / rows,
          )
        : Offset(width * random.nextDouble(), height * random.nextDouble());
    final radius = cell * (base ? between(1.2, 1.55) : between(0.3, 0.9));
    final squash = between(0.82, 1.25);
    final phase = between(0, 2 * math.pi);
    final tilt = between(-0.6, 0.6);
    final speed = (base ? speeds[column] : 1) * between(0.65, 1.35);
    final drift = between(-1, 1);
    // Big blobs keep uneven, smaller faces while packed together, leaving dark
    // gaps between them.
    final spacing = math.min(width / columns, height / rows);
    final packed = math.min(
      1.0,
      spacing *
          (base ? between(0.34, 0.8) : between(0.12, 0.4)) /
          (radius * (1 - rim * 1.5)),
    );

    // Blobs near the point of impact burst out first.
    final from = Offset(width * 0.52, target.dy * 0.6);
    final delay = 0.3 * (target.dx - from.dx).abs() / width;
    final burst = Curves.easeOutCubic.transform(
      ((impact - delay) / (1 - delay)).clamp(0.0, 1.0),
    );
    if (burst <= 0) continue;

    // Slow drift while covering, then a rise that gathers speed.
    final hold = ((t - _splashEnd) / (_liftStart - _splashEnd)).clamp(0.0, 1.0);
    final rise = math.pow(lift / 0.7, 1.6).toDouble();
    // Blobs thin out and stretch as they pull apart, then shrink away.
    final thin = 1 - (base ? 0.55 : 0.75) * math.min(1.0, lift * 2.6);
    final fade = 1 - ((lift - 0.55) / 0.3).clamp(0.0, 1.0);
    final stretch = 1 + 0.6 * math.min(1.0, lift * 3);

    final center = Offset.lerp(from, target, burst)! +
        Offset(
          cell * 0.1 * drift * hold,
          -cell * 0.12 * hold - travel * rise * speed,
        );
    final r = radius * (0.3 + 0.7 * burst) * thin * fade;
    final ry = r * squash * stretch;
    // Skip blobs that have gone or left the screen, along with their shadows.
    if (r <= 0 || center.dy + ry * 1.2 < -30) continue;
    // Blobs also narrow as they rise, so that they string out into drips.
    final rx = r * (1 - 0.2 * math.min(1.0, lift * 3));
    order.add(
      _blob(
        center,
        rx,
        ry,
        phase,
        rim,
        tilt * (1 - math.min(1, lift * 4)),
        packed + (1 - packed) * math.min(1.0, lift * 2.5),
      ),
    );
  }
  return blobs..addAll(order);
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

class _FoamPainter extends CustomPainter {
  const _FoamPainter(this.foam, this.t);

  final FoamSplashTransition foam;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final blobs = foamBlobs(size, t, droplets: foam.droplets, rim: foam.rim);
    if (blobs.isEmpty) return;

    if (foam.shadowColor.a > 0) {
      // One shape for all blobs, so overlapping shadows do not add up.
      final silhouette = Path();
      for (final blob in blobs) {
        silhouette.addPath(blob.outline, const Offset(0, 14));
      }
      canvas.drawPath(
        silhouette,
        Paint()
          ..color = foam.shadowColor
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }

    // All the rims go down first, so the foam reads as one mass with the faces
    // merging on top of it.
    final rim = Paint()..color = foam.borderColor;
    for (final blob in blobs) {
      canvas.drawPath(blob.outline, rim);
    }
    final face = Paint()..color = foam.color;
    for (final blob in blobs) {
      canvas.drawPath(blob.face, face);
    }
  }

  @override
  bool shouldRepaint(_FoamPainter oldDelegate) =>
      t != oldDelegate.t || foam != oldDelegate.foam;
}
