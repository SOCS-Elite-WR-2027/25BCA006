import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_plant_count/app.dart';
import 'package:nursery_plant_count/models/plant.dart';
import 'package:nursery_plant_count/providers/nursery_provider.dart';
import 'package:nursery_plant_count/services/nursery_repository.dart';

void main() {
  NurseryProvider createTestProvider() {
    return NurseryProvider(
      repository: NurseryRepository(storage: InMemoryNurseryStorage()),
      initialPlants: const [
        Plant(
          id: 'p1',
          name: 'Rose Bush',
          category: 'Flowers',
          location: 'Greenhouse A',
          quantity: 100,
          lowStockThreshold: 20,
        ),
        Plant(
          id: 'p2',
          name: 'Mango Graft',
          category: 'Fruit Trees',
          location: 'Shade House 1',
          quantity: 12,
          lowStockThreshold: 25,
          status: PlantStatus.needsAttention,
        ),
      ],
      initialEntries: const [],
    );
  }

  testWidgets('app displays dashboard KPIs, restock alerts, and bottom navigation',
      (tester) async {
    await tester.pumpWidget(NurseryApp(provider: createTestProvider()));

    expect(find.text('Good morning'), findsWidgets);
    expect(find.text('Remaining stock'), findsOneWidget);
    expect(find.text('Restock alerts'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Plants'), findsOneWidget);
    expect(find.text('Count'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
  });

  testWidgets('user can switch tabs and add a new plant variety',
      (tester) async {
    final provider = createTestProvider();
    await tester.pumpWidget(NurseryApp(provider: provider));

    await tester.tap(find.text('Plants'));
    await tester.pumpAndSettle();
    expect(find.text('Add variety'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add variety'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Variety name'),
      'Jasmine Cutting',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Section / Greenhouse'),
      'Shade House 2',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Opening qty'),
      '45',
    );

    final saveButton = find.text('Add variety').last;
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(provider.totalVarieties, 3);
    expect(provider.totalPlants, 157);
  });

  testWidgets('stock count screen records addition and shows report entry',
      (tester) async {
    final provider = createTestProvider();
    await tester.pumpWidget(NurseryApp(provider: provider));

    await tester.tap(find.text('Count'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rose Bush (100 left)').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Saplings added'), '25');
    await tester.pump();
    expect(find.text('100 → 125'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save addition'));
    await tester.pumpAndSettle();

    expect(provider.findPlantById('p1')?.quantity, 125);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('+25'), findsWidgets);
  });
}
