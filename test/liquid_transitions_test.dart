import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:animated_page_transition/src/transitions/liquid_layers.dart';

Widget _app(AnimatedTransition transition) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => context.pushAnimated<void>(
            const Scaffold(body: Text('second')),
            transition: transition,
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

Future<void> _pushAndPop(WidgetTester tester, AnimatedTransition t) async {
  await tester.pumpWidget(_app(t));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text('second'), findsOneWidget);

  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text('second'), findsNothing);
}

void main() {
  const size = Size(100, 200);

  group('liquidCoverPath', () {
    test('a zero lobe gives a straight front', () {
      for (final direction in WipeDirection.values) {
        final bounds =
            liquidCoverPath(size, direction, 0.5, (u, p) => 0).getBounds();
        final expected = wipeCoverPath(size, direction, 0.5, 0).getBounds();
        expect(bounds, expected);
      }
    });

    test('is empty at 0 and full at 1', () {
      expect(
        liquidCoverPath(size, WipeDirection.leftToRight, 0, (u, p) => 1)
            .getBounds()
            .isEmpty,
        isTrue,
      );
      expect(
        liquidCoverPath(size, WipeDirection.leftToRight, 1, (u, p) => 1)
            .getBounds(),
        const Rect.fromLTWH(0, 0, 100, 200),
      );
    });

    test('a positive lobe pushes the front ahead at that position', () {
      // At the middle of the screen (u = 0.5) the lobe is 0.2 of the width,
      // so the front is at x = 50 + 20 = 70. Near the top it is still at 50.
      final path = liquidCoverPath(
        size,
        WipeDirection.leftToRight,
        0.5,
        (u, p) => 0.2 * math.sin(math.pi * u),
      );
      expect(path.contains(const Offset(65, 100)), isTrue);
      expect(path.contains(const Offset(65, 5)), isFalse);
    });

    test('a negative lobe pulls the front back at that position', () {
      final path = liquidCoverPath(
        size,
        WipeDirection.leftToRight,
        0.5,
        (u, p) => -0.2 * math.sin(math.pi * u),
      );
      expect(path.contains(const Offset(20, 100)), isTrue);
      expect(path.contains(const Offset(40, 100)), isFalse);
    });
  });

  testWidgets('LiquidWaveTransition pushes and pops', (tester) async {
    await _pushAndPop(tester, const LiquidWaveTransition());
  });

  testWidgets('LiquidWashTransition pushes and pops', (tester) async {
    await _pushAndPop(tester, const LiquidWashTransition());
  });

  testWidgets('liquid transitions work in every direction', (tester) async {
    for (final direction in WipeDirection.values) {
      await _pushAndPop(
        tester,
        LiquidWaveTransition(direction: direction, waves: 3, amplitude: 0.2),
      );
      await _pushAndPop(
        tester,
        LiquidWashTransition(direction: direction, turbulence: 0.3),
      );
    }
  });

  testWidgets('liquid transitions work with extreme settings', (tester) async {
    await _pushAndPop(tester, const LiquidWaveTransition(colors: []));
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(waves: 0, amplitude: 0, stagger: 1),
    );
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(amplitude: 0.5, spins: -3),
    );
    await _pushAndPop(tester, const LiquidWashTransition(colors: []));
    await _pushAndPop(
      tester,
      const LiquidWashTransition(turbulence: 0, softness: 0),
    );
    await _pushAndPop(
      tester,
      const LiquidWashTransition(turbulence: 0.5, softness: 40, stagger: 1),
    );
  });

  group('foamCoverPath', () {
    test('is empty at 0 and full at 1', () {
      expect(
        foamCoverPath(size, 0, index: 0).getBounds().isEmpty,
        isTrue,
      );
      expect(
        foamCoverPath(size, 1, index: 0).getBounds(),
        const Rect.fromLTWH(0, 0, 100, 200),
      );
    });

    test('grows as a circle from the bottom-right corner without billows', () {
      // Radius to the far corner is sqrt(100^2 + 200^2), about 223.6. Halfway
      // the front is about 111.8 from the corner.
      final path = foamCoverPath(
        size,
        0.5,
        index: 1,
        crests: 0,
        billow: 0,
        spins: 0,
        droplets: false,
      );
      expect(path.contains(const Offset(50, 200)), isTrue);
      expect(path.contains(const Offset(0, 0)), isFalse);
    });

    test('uses the origin when one is given', () {
      final path = foamCoverPath(
        size,
        0.5,
        index: 1,
        origin: Offset.zero,
        crests: 0,
        billow: 0,
        spins: 0,
        droplets: false,
      );
      // The centre is inside and the far corner, about 223.6 away, is not.
      expect(path.contains(Offset.zero), isTrue);
      expect(path.contains(const Offset(100, 200)), isFalse);
    });
  });

  testWidgets('FoamWaveTransition pushes and pops', (tester) async {
    await _pushAndPop(tester, const FoamWaveTransition());
  });

  testWidgets('FoamWaveTransition works with extreme settings', (tester) async {
    await _pushAndPop(tester, const FoamWaveTransition(colors: []));
    await _pushAndPop(
      tester,
      const FoamWaveTransition(crests: 0, billow: 0, droplets: false),
    );
    await _pushAndPop(
      tester,
      const FoamWaveTransition(crests: 12, billow: 0.5, spins: -3, stagger: 1),
    );
  });
}
