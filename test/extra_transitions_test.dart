import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

void main() {
  test('randomTransition picks from the slideshow effects', () {
    expect(slideshowTransitions, contains(randomTransition()));
  });

  testWidgets('NoTransition shows the page at once', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => context.pushAnimated<void>(
              const Text('second'),
              transition: const NoTransition(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    expect(find.text('open'), findsNothing);
  });
}
