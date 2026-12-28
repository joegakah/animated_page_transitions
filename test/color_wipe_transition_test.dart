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

  group('wipeCoverRect', () {
    test('sweeps from the left edge', () {
      expect(wipeCoverRect(size, WipeDirection.leftToRight, 0.5),
          const Rect.fromLTWH(0, 0, 50, 200));
    });

    test('sweeps from the right edge', () {
      expect(wipeCoverRect(size, WipeDirection.rightToLeft, 0.25),
          const Rect.fromLTWH(75, 0, 25, 200));
    });

    test('sweeps from the top edge', () {
      expect(wipeCoverRect(size, WipeDirection.topToBottom, 0.5),
          const Rect.fromLTWH(0, 0, 100, 100));
    });

    test('sweeps from the bottom edge', () {
      expect(wipeCoverRect(size, WipeDirection.bottomToTop, 0.25),
          const Rect.fromLTWH(0, 150, 100, 50));
    });

    test('is empty at 0 and full at 1 for every direction', () {
      for (final direction in WipeDirection.values) {
        expect(wipeCoverRect(size, direction, 0).isEmpty, isTrue);
        expect(wipeCoverRect(size, direction, 1),
            const Rect.fromLTWH(0, 0, 100, 200));
      }
    });

    test('clamps progress outside 0 to 1', () {
      expect(wipeCoverRect(size, WipeDirection.leftToRight, 2),
          const Rect.fromLTWH(0, 0, 100, 200));
      expect(
          wipeCoverRect(size, WipeDirection.leftToRight, -1).isEmpty, isTrue);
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
