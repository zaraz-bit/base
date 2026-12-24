import 'package:flutter_test/flutter_test.dart';
import 'package:base_fitness/main.dart';

void main() {
  testWidgets('creates the Base Fitness application root', (tester) async {
    await tester.pumpWidget(const BaseFitnessApp());
    expect(find.byType(BaseFitnessApp), findsOneWidget);
  });
}
