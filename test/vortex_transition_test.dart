import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('VortexTransition ends showing the whole page', () {
    for (final direction in WipeDirection.values) {
      expectAssembled(VortexTransition(direction: direction).piecesAt);
    }
  });

  testWidgets('VortexTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const VortexTransition());
    await pushAndPop(tester, const VortexTransition(tileSize: 120));
    await pushAndPop(
      tester,
      const VortexTransition(colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
