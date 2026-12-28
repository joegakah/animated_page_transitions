import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

Widget _app({ColorWipeTransition transition = const ColorWipeTransition()}) {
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

void main() {
  const size = Size(100, 200);

  group('wipeCoverPath', () {
    Rect bounds(WipeDirection d, double p, [double curvature = 0]) =>
        wipeCoverPath(size, d, p, curvature).getBounds();

    test('sweeps straight from the left edge', () {
      expect(bounds(WipeDirection.leftToRight, 0.5),
          const Rect.fromLTWH(0, 0, 50, 200));
    });

    test('sweeps straight from the right edge', () {
      expect(bounds(WipeDirection.rightToLeft, 0.25),
          const Rect.fromLTWH(75, 0, 25, 200));
    });

    test('sweeps straight from the top edge', () {
      expect(bounds(WipeDirection.topToBottom, 0.5),
          const Rect.fromLTWH(0, 0, 100, 100));
    });

    test('sweeps straight from the bottom edge', () {
      expect(bounds(WipeDirection.bottomToTop, 0.25),
          const Rect.fromLTWH(0, 150, 100, 50));
    });

    test('is empty at 0 and full at 1 for every direction', () {
      for (final direction in WipeDirection.values) {
        expect(
            wipeCoverPath(size, direction, 0, 0).getBounds().isEmpty, isTrue);
        expect(bounds(direction, 1), const Rect.fromLTWH(0, 0, 100, 200));
        // A bow never leaks past the screen, even when it is strong.
        expect(bounds(direction, 1, 0.5), const Rect.fromLTWH(0, 0, 100, 200));
      }
    });

    test('clamps progress outside 0 to 1', () {
      expect(bounds(WipeDirection.leftToRight, 2),
          const Rect.fromLTWH(0, 0, 100, 200));
      expect(
          wipeCoverPath(size, WipeDirection.leftToRight, -1, 0)
              .getBounds()
              .isEmpty,
          isTrue);
    });

    test('positive curvature bulges the middle ahead of the sides', () {
      // Halfway, the sides sit at x = 50 and the middle at x = 50 + 20.
      final curved = wipeCoverPath(size, WipeDirection.leftToRight, 0.5, 0.2);
      expect(curved.contains(const Offset(60, 100)), isTrue);
      expect(curved.contains(const Offset(60, 10)), isFalse);
    });

    test('negative curvature pulls the middle back', () {
      final curved = wipeCoverPath(size, WipeDirection.leftToRight, 0.5, -0.2);
      expect(curved.contains(const Offset(20, 100)), isTrue);
      expect(curved.contains(const Offset(40, 100)), isFalse);
    });

    test('curvature follows the direction of the sweep', () {
      // Bottom to top the sweep is 200 tall, so the bow is 0.2 * 200 = 40.
      // Halfway the front reaches y = 200 - (100 + 40) = 60 in the middle.
      final curved = wipeCoverPath(size, WipeDirection.bottomToTop, 0.5, 0.2);
      expect(curved.contains(const Offset(50, 70)), isTrue);
      expect(curved.contains(const Offset(50, 50)), isFalse);
    });
  });

  testWidgets('pushes and pops a page', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    expect(find.text('open'), findsNothing);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('works in every direction and with extreme settings',
      (tester) async {
    final configs = [
      for (final direction in WipeDirection.values)
        ColorWipeTransition(direction: direction),
      const ColorWipeTransition(colors: []),
      const ColorWipeTransition(stagger: 1, curve: Curves.easeOutBack),
      const ColorWipeTransition(stagger: 0),
      ColorWipeTransition(curvature: 0.5),
      ColorWipeTransition(
        curvature: -0.5,
        direction: WipeDirection.bottomToTop,
      ),
    ];
    for (final config in configs) {
      await tester.pumpWidget(_app(transition: config));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('second'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
