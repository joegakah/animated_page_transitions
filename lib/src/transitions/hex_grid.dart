import 'dart:math' as math;
import 'dart:ui';

/// Centers of pointed-top hexagons of [radius] that together cover [size].
List<Offset> hexCenters(Size size, double radius) {
  final width = math.sqrt(3) * radius;
  final height = 1.5 * radius;
  return [
    for (var row = 0; row * height <= size.height + radius; row++)
      for (var col = 0; col * width <= size.width + width; col++)
        Offset(col * width + (row.isOdd ? width / 2 : 0), row * height),
  ];
}

/// The outline of a pointed-top hexagon.
Path hexPath(Offset center, double radius) {
  return Path()
    ..addPolygon(
      [
        for (var i = 0; i < 6; i++)
          center + Offset.fromDirection(math.pi / 3 * i - math.pi / 2, radius),
      ],
      true,
    );
}
