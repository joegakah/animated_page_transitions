import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

import 'transition_checks.dart';

void main() {
  test('ShredTransition ends showing the whole page', () {
    expectAssembled(const ShredTransition().piecesAt);
  });

  testWidgets('ShredTransition pushes and pops', (tester) async {
    await pushAndPop(tester, const ShredTransition());
    await pushAndPop(tester, const ShredTransition(strips: 1));
  });
}
