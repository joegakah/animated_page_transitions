import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('DissolveTransition ends showing the whole page', () {
    expectFullReveal(const DissolveTransition().pathAt);
  });

  testWidgets('DissolveTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const DissolveTransition());
    await pushAndPop(tester, const DissolveTransition(blockSize: 200));
    await pushAndPop(
      tester,
      const DissolveTransition(colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
