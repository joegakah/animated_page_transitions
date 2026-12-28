import 'package:flutter_test/flutter_test.dart';
import 'package:animated_page_transition_example/main.dart';

void main() {
  testWidgets('demo starts', (tester) async {
    await tester.pumpWidget(const TransitionDemoApp());
    expect(find.text('Page transitions'), findsOneWidget);
  });
}
