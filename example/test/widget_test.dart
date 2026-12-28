import 'package:animated_page_transition_example/catalog.dart';
import 'package:animated_page_transition_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settle(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(milliseconds: 100));

Future<void> _start(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const TransitionDemoApp());
  await _settle(tester);
}

void main() {
  testWidgets('every transition plays and opens full screen', (tester) async {
    await _start(tester, const Size(1280, 1000));
    expect(find.text('Page transitions'), findsOneWidget);

    for (final entry in entries) {
      final tile = find.widgetWithText(ListTile, entry.name);
      await tester.scrollUntilVisible(
        tile,
        120,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('library')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(tile);
      await _settle(tester);
      // Play it back the other way, then with a preset palette.
      await tester.tap(find.byKey(const ValueKey('stage')));
      await _settle(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sunset'));
      await tester.tap(find.byTooltip('Replay'));
      await _settle(tester);
      await tester.tap(find.byTooltip('Open full screen'));
      await _settle(tester);
      // The None entry has no animation but still opens the page.
      await tester.tap(find.text('Back'));
      await _settle(tester);
      expect(tester.takeException(), isNull, reason: entry.name);
    }
  });

  testWidgets('fits a phone, with custom colors and looping', (tester) async {
    await _start(tester, const Size(360, 700));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Custom'));
    await _settle(tester);
    await tester.tap(find.byTooltip('Loop'));
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('Loop'));
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });
}
