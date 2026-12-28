import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('HoneycombTransition ends showing the whole page', () {
    expectAssembled(const HoneycombTransition().piecesAt);
  });

  testWidgets('HoneycombTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const HoneycombTransition());
    await pushAndPop(
        tester,
        const HoneycombTransition(
            cellRadius: 300, backdrop: Colors.transparent));
    await pushAndPop(
      tester,
      const HoneycombTransition(colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
