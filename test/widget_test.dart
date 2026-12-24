import 'package:flutter_test/flutter_test.dart';
import 'package:base_fitness/main.dart';

void main() {
  testWidgets('shows the Base Fitness starter screen', (tester) async {
    await tester.pumpWidget(const BaseFitnessApp());
    expect(find.text('Base Fitness'), findsOneWidget);
    expect(find.text('نسخه آزمایشی ۰.۱'), findsOneWidget);
    expect(find.text('کتابخانه حرکات'), findsOneWidget);
  });
}
