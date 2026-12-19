import 'package:flutter_test/flutter_test.dart';
import 'package:sp/main.dart';

void main() {
  testWidgets('StudyPlan app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyPlanApp());

    expect(find.text('StudyPlan'), findsWidgets);
  });
}