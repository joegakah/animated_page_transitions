import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

const oldColor = Color(0xFF00FF00);
const newColor = Color(0xFFFF0000);

/// Colors at a few points of the frame at [value].
Future<List<Color>> _frame(
  WidgetTester tester,
  AnimatedTransition transition,
  double value,
) async {
  final key = GlobalKey();
  final controller =
      AnimationController(vsync: tester, duration: Duration.zero);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TransitionPreview(
          key: UniqueKey(),
          transition: transition,
          animation: controller,
          from: const ColoredBox(color: oldColor),
          to: const ColoredBox(color: newColor),
        ),
      ),
    ),
  );
  controller.value = value;
  await tester.pump();
  expect(tester.takeException(), isNull);

  late final List<Color> colors;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    colors = [
      for (final at in const [Offset(0.3, 0.3), Offset(0.7, 0.6)])
        () {
          final x = (image.width * at.dx).floor();
          final y = (image.height * at.dy).floor();
          final i = (y * image.width + x) * 4;
          return Color.fromARGB(
            255,
            data!.getUint8(i),
            data.getUint8(i + 1),
            data.getUint8(i + 2),
          );
        }(),
    ];
    image.dispose();
  });
  return colors;
}

/// Tests each effect from end to end.
void sceneTests(List<SceneTransition> effects) {
  for (final effect in effects) {
    final name = '${effect.runtimeType}';

    testWidgets('$name goes from the old page to the new', (tester) async {
      for (final direction in WipeDirection.values) {
        final transition = effect.copyWith(direction: direction);
        for (final color in await _frame(tester, transition, 0.001)) {
          expect(color.g, greaterThan(0.85), reason: 'start, $direction');
          expect(color.r, lessThan(0.15), reason: 'start, $direction');
        }
        for (final color in await _frame(tester, transition, 0.999)) {
          expect(color.r, greaterThan(0.85), reason: 'end, $direction');
          expect(color.g, lessThan(0.15), reason: 'end, $direction');
        }
        for (final value in [0.25, 0.5, 0.75]) {
          await _frame(tester, transition, value);
        }
      }
    });

    testWidgets('$name pushes and pops', (tester) async {
      await pushAndPop(tester, effect);
      await pushAndPop(
        tester,
        effect.copyWith(
          colors: const [Color(0xFF4CC9F0), Color(0xFF7209B7)],
          backdrop: Colors.transparent,
        ),
      );
    });
  }
}
