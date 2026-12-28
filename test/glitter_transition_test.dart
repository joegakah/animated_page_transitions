import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('GlitterTransition ends showing the whole page', () {
    for (final direction in WipeDirection.values) {
      expectAssembled(GlitterTransition(direction: direction).piecesAt);
    }
  });

  testWidgets('GlitterTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const GlitterTransition());
    await pushAndPop(tester, const GlitterTransition(cellRadius: 80));
    await pushAndPop(
      tester,
      const GlitterTransition(colors: [Color(0xFF4CC9F0), Color(0xFF7209B7)]),
    );
  });
}
