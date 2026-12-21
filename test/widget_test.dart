import 'package:avvare_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Theme preview shows concept demo badge and 3 steps', (
    tester,
  ) async {
    await tester.pumpWidget(const AvvareApp());

    expect(find.text('Concept demo'), findsOneWidget);
    expect(find.text('Take the Test'), findsOneWidget);
    expect(find.text('Get Results'), findsOneWidget);
    expect(find.text('Understand'), findsOneWidget);
  });
}
