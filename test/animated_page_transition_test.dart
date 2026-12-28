import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

Widget _app({RippleTransition transition = const RippleTransition()}) {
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

  testWidgets('works with extreme settings', (tester) async {
    for (final config in const [
      RippleTransition(colors: []),
      RippleTransition(stagger: 1, curve: Curves.easeOutBack),
      RippleTransition(waveHeight: 500, waveCount: 0),
    ]) {
      await tester.pumpWidget(_app(transition: config));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('second'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('AnimatedPage works with Navigator.pages', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          pages: const [AnimatedPage<void>(child: Text('from a page'))],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('from a page'), findsOneWidget);
  });
}
