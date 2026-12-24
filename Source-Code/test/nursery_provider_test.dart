import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_plant_count/models/count_entry.dart';
import 'package:nursery_plant_count/models/plant.dart';
import 'package:nursery_plant_count/providers/nursery_provider.dart';
import 'package:nursery_plant_count/services/nursery_repository.dart';

void main() {
  group('NurseryProvider', () {
    late InMemoryNurseryStorage storage;
    late NurseryRepository repository;
    late NurseryProvider provider;

    setUp(() {
      storage = InMemoryNurseryStorage();
      repository = NurseryRepository(storage: storage);
      provider = NurseryProvider(
        repository: repository,
        initialPlants: const [
          Plant(
            id: 'p1',
            name: 'Mango Graft',
            category: 'Fruit Trees',
            location: 'Shade House 1',
            quantity: 40,
            lowStockThreshold: 20,
          ),
        ],
        initialEntries: const [],
      );
    });

    test('adds a new variety and records opening stock', () {
      final result = provider.addVariety(
        name: 'Coconut Seedling',
        category: 'Fruit Trees',
        location: 'Open Yard',
        quantity: 60,
        lowStockThreshold: 15,
      );

      expect(result.ok, isTrue);
      expect(provider.totalVarieties, 2);
      expect(provider.totalPlants, 100);
      expect(provider.entries.first.type, StockTransactionType.opening);
      expect(provider.entries.first.delta, 60);
    });

    test('rejects duplicate variety names case-insensitively', () {
      final result = provider.addVariety(
        name: 'mango graft',
        category: 'Fruit Trees',
        location: 'Shade House 1',
        quantity: 10,
      );

      expect(result.ok, isFalse);
      expect(provider.totalVarieties, 1);
    });

    test('records propagation additions and updates remaining stock', () {
      final result = provider.recordAddition('p1', 25, note: 'New grafts');

      expect(result.ok, isTrue);
      expect(provider.findPlantById('p1')?.quantity, 65);
      expect(provider.totalAdditions, 25);
      expect(provider.entries.first.type, StockTransactionType.addition);
      expect(provider.entries.first.previousQuantity, 40);
      expect(provider.entries.first.resultingQuantity, 65);
    });

    test('records customer sales and blocks overselling', () {
      final validSale = provider.recordSale('p1', 15, note: 'Retail order');
      expect(validSale.ok, isTrue);
      expect(provider.findPlantById('p1')?.quantity, 25);
      expect(provider.totalSales, 15);

      final oversell = provider.recordSale('p1', 30);
      expect(oversell.ok, isFalse);
      expect(provider.findPlantById('p1')?.quantity, 25);
    });

    test('records physical count adjustments with signed delta', () {
      final result = provider.recordPhysicalCount('p1', 32, note: 'Audit');

      expect(result.ok, isTrue);
      expect(provider.findPlantById('p1')?.quantity, 32);
      expect(provider.entries.first.type, StockTransactionType.adjustment);
      expect(provider.entries.first.delta, -8);
    });

    test('persists varieties and entries across repository reload', () async {
      provider.addVariety(
        name: 'Guava Sapling',
        category: 'Fruit Trees',
        location: 'Bed 4',
        quantity: 50,
      );
      await Future<void>.delayed(Duration.zero);

      final reloaded = NurseryProvider(repository: repository);
      await reloaded.initialize();

      expect(reloaded.totalVarieties, 2);
      expect(reloaded.totalPlants, 90);
      expect(reloaded.entries, hasLength(1));
      expect(reloaded.entries.first.plantName, 'Guava Sapling');
    });
  });
}
