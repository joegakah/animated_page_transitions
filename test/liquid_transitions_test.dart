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

  testWidgets('LiquidWaveTransition works in every direction', (tester) async {
    for (final direction in WipeDirection.values) {
      await _pushAndPop(
        tester,
        LiquidWaveTransition(direction: direction, waves: 3, amplitude: 0.2),
      );
      await _pushAndPop(
        tester,
        LiquidWaveTransition(
          direction: direction,
          spikes: 7,
          amplitude: 0.2,
          droplets: true,
        ),
      );
    }
  });

  testWidgets('LiquidWaveTransition works with extreme settings',
      (tester) async {
    await _pushAndPop(tester, const LiquidWaveTransition(colors: []));
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(waves: 0, amplitude: 0, stagger: 1),
    );
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(amplitude: 0.5, spins: -3),
    );
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(
        spikes: 20,
        amplitude: 0.5,
        spins: -2,
        droplets: true,
        stagger: 1,
      ),
    );
    await _pushAndPop(
      tester,
      const LiquidWaveTransition(spikes: 0, droplets: true, colors: []),
    );
  });
}
