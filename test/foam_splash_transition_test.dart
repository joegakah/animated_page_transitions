import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

void main() {
  const sizes = [Size(400, 800), Size(1600, 900), Size(100, 1200)];

  test('the foam hides the whole screen when the page is swapped', () {
    for (final size in sizes) {
      final blobs = foamBlobs(size, 0.28);
      for (var x = 0.0; x <= size.width; x += size.width / 40) {
        for (var y = 0.0; y <= size.height; y += size.height / 80) {
          expect(
            blobs.any((b) => b.outline.contains(Offset(x, y))),
            isTrue,
            reason: '$size at $x, $y',
          );
        }
      }
    }
  });

  test('the foam starts at the top edge and is gone at the end', () {
    for (final size in sizes) {
      expect(foamBlobs(size, 0), isEmpty);
      expect(foamBlobs(size, 1), isEmpty);
      expect(foamBlobs(size, 0.99), isEmpty);
      for (final blob in foamBlobs(size, 0.001)) {
        expect(blob.outline.getBounds().bottom, lessThan(size.height * 0.1));
      }
    }
  });

  testWidgets('FoamSplashTransition pushes and pops', (tester) async {
    for (final transition in const [
      FoamSplashTransition(),
      FoamSplashTransition(
        rim: 0,
        droplets: 0,
        shadowColor: Colors.transparent,
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.pushAnimated<void>(
                const Scaffold(body: Text('second')),
                transition: transition,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('second'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('second'), findsNothing);
    }
  });
}
