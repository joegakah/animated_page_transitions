import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:animated_page_transition/src/transitions/piece_reveal.dart';

const sizes = [Size(400, 800), Size(1200, 700)];

Iterable<Offset> samples(Size size) sync* {
  for (var x = 0.5; x < size.width; x += size.width / 23) {
    for (var y = 0.5; y < size.height; y += size.height / 29) {
      yield Offset(x, y);
    }
  }
}

/// A reveal path must show nothing at 0 and the whole page at 1.
void expectFullReveal(Path Function(Size, double) pathAt) {
  for (final size in sizes) {
    expect(pathAt(size, 0).getBounds().isEmpty, isTrue);
    final path = pathAt(size, 1);
    for (final point in samples(size)) {
      expect(path.contains(point), isTrue, reason: '$size at $point');
    }
  }
}

/// Pieces must be absent at 0 and sit exactly on the whole page at 1.
void expectAssembled(PiecesBuilder piecesAt) {
  for (final size in sizes) {
    expect(piecesAt(size, 0), isEmpty);
    final pieces = piecesAt(size, 1);
    for (final piece in pieces) {
      expect(piece.offset.distance, closeTo(0, 0.001));
      expect(piece.scaleX, closeTo(1, 0.001));
      expect(piece.scaleY, closeTo(1, 0.001));
      expect(piece.flash, closeTo(0, 0.001));
      expect(piece.tint, closeTo(0, 0.001));
    }
    for (final point in samples(size)) {
      expect(
        pieces.any(
          (p) => p.shape?.contains(point) ?? p.bounds.contains(point),
        ),
        isTrue,
        reason: '$size at $point',
      );
    }
  }
}

/// Pushes and pops a page, stepping through the frames of both.
Future<void> pushAndPop(WidgetTester tester, AnimatedTransition t) async {
  await tester.pumpWidget(
    MaterialApp(
      // A new key each time, so that nothing carries over between calls.
      key: UniqueKey(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => context.pushAnimated<void>(
              const Scaffold(body: Center(child: TextField())),
              transition: t,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  expect(tester.takeException(), isNull);

  // The page must be usable and keep its state once the transition is over.
  await tester.enterText(find.byType(TextField), 'kept');
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pump();
  await tester.pump(t.duration ~/ 2);
  expect(tester.takeException(), isNull);
  expect(find.text('kept'), findsOneWidget);
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  expect(find.byType(TextField), findsNothing);
}
