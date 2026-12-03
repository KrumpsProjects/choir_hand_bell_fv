import 'package:flutter_test/flutter_test.dart';
import 'package:choir_hand_bell/main.dart';

void main() {
  testWidgets('ChoirHandBellApp loads main home page title', (WidgetTester tester) async {
    await tester.pumpWidget(const ChoirHandBellApp());

    // Verify title text is present
    expect(find.text('Choir Hand Bell'), findsOneWidget);
  });
}
