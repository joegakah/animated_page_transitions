import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('CheckerboardTransition ends showing the whole page', () {
    for (final direction in WipeDirection.values) {
      expectFullReveal(CheckerboardTransition(direction: direction).pathAt);
    }
  });

  testWidgets('CheckerboardTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const CheckerboardTransition());
    await pushAndPop(
        tester,
        const CheckerboardTransition(
            columns: 1, direction: WipeDirection.bottomToTop));
    await pushAndPop(
      tester,
      const CheckerboardTransition(
          colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
