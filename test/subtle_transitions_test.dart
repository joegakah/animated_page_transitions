import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'scene_checks.dart';

void main() {
  sceneTests(const [
    CrossFadeTransition(),
    PushTransition(),
    SplitTransition(),
    RevealTransition(),
    CutTransition(),
    RandomBarsTransition(),
    ShapeTransition(),
    UncoverTransition(),
    CoverTransition(),
    FlashTransition(),
  ]);

  // The route has to hand the old page to the effect, whatever kind of route
  // the old page is on.
  for (final paged in [false, true]) {
    testWidgets('the old page moves in a real push, paged: $paged',
        (tester) async {
      final key = GlobalKey();
      final navigator = GlobalKey<NavigatorState>();
      const push = PushTransition(direction: WipeDirection.leftToRight);
      const next = ColoredBox(color: newColor, child: SizedBox.expand());
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: navigator,
            home: const Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: ColoredBox(color: oldColor)),
                Expanded(child: ColoredBox(color: Color(0xFF0000FF))),
              ],
            ),
          ),
        ),
      );
      navigator.currentState!.push<void>(
        paged
            ? const AnimatedPage<void>(child: next, transition: push)
                .createRoute(navigator.currentContext!)
            : AnimatedPageRoute<void>(page: next, transition: push),
      );

      // Halfway: the new page is on the left, and the old page's left half,
      // which is green, has been pushed to the right.
      Future<Color> at(double x) async {
        late Color color;
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data =
              await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          final i =
              (image.height ~/ 2 * image.width + (image.width * x).floor()) * 4;
          color = Color.fromARGB(
            255,
            data!.getUint8(i),
            data.getUint8(i + 1),
            data.getUint8(i + 2),
          );
          image.dispose();
        });
        return color;
      }

      await tester.pump();
      await tester.pump(push.duration ~/ 2);
      expect((await at(0.25)).r, greaterThan(0.85));
      expect((await at(0.75)).g, greaterThan(0.85));

      await tester.pumpAndSettle();
      expect((await at(0.75)).r, greaterThan(0.85));

      // And it comes back the same way.
      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(push.duration ~/ 2);
      expect((await at(0.75)).g, greaterThan(0.85));
      await tester.pumpAndSettle();
      expect((await at(0.75)).b, greaterThan(0.85));
      expect(tester.takeException(), isNull);
    });
  }
}
