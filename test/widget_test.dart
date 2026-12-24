import 'package:flutter_test/flutter_test.dart';
import 'package:base_fitness/main.dart';

void main() {
  testWidgets('loads exercise and muscle library', (tester) async {
    await tester.pumpWidget(const BaseFitnessApp());
    await tester.pumpAndSettle();
    expect(find.text('Base Fitness'), findsOneWidget);
    expect(find.text('کتابخانه تمرین'), findsOneWidget);
    expect(find.text('1324 حرکت ورزشی'), findsOneWidget);
    expect(find.text('حرکات'), findsOneWidget);
    expect(find.text('عضلات'), findsOneWidget);
  });
}
