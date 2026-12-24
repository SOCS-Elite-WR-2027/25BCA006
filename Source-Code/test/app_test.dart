import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_plant_count/app.dart';

void main() {
  testWidgets('app displays the dashboard and bottom navigation', (tester) async {
    await tester.pumpWidget(const NurseryApp());

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Plants'), findsOneWidget);
    expect(find.text('Count'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
  });
}
