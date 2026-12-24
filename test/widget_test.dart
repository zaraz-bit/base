import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:base_fitness/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('creates the Base Fitness application root', (tester) async {
    await tester.pumpWidget(const BaseFitnessApp());
    expect(find.byType(BaseFitnessApp), findsOneWidget);
  });
}
