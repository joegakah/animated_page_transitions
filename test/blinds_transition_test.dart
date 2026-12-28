import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('BlindsTransition ends showing the whole page', () {
    for (final direction in WipeDirection.values) {
      expectFullReveal(BlindsTransition(direction: direction).pathAt);
    }
  });

  testWidgets('BlindsTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const BlindsTransition());
    await pushAndPop(tester,
        const BlindsTransition(slats: 1, direction: WipeDirection.topToBottom));
    await pushAndPop(
      tester,
      const BlindsTransition(colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
