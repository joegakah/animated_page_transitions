import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'transition_checks.dart';

void main() {
  test('the screen is clear at both ends', () {
    expect(splashFrameAt(0), isNull);
    expect(splashFrameAt(1), isNull);
    expect(splashFrameAt(0.01), 0);
  });

  test('the water hides the whole screen when the page is swapped', () {
    for (final size in [...sizes, const Size(100, 1200)]) {
      // The swap is on frame 19; check the frames either side of it too.
      for (var frame = 17; frame <= 21; frame++) {
        final silhouette = splashLayers(size, frame).first;
        final bottom = [
          Offset(1, size.height - 1),
          Offset(size.width / 2, size.height - 1),
        ];
        for (final point in [...samples(size), ...bottom]) {
          expect(
            silhouette.contains(point),
            isTrue,
            reason: 'frame $frame, $size at $point',
          );
        }
      }
    }
  });

  test('a tall screen shows the splash from the first frame', () {
    const size = Size(400, 800);
    for (var frame = 0; frame < 12; frame++) {
      final bounds = splashLayers(size, frame).first.getBounds();
      expect(bounds.overlaps(Offset.zero & size), isTrue, reason: '$frame');
    }
  });

  testWidgets('SplashTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const SplashTransition());
  });
}
