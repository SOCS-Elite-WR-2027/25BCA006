import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/count_entry.dart';
import '../models/plant.dart';

class NurseryProvider extends ChangeNotifier {
  NurseryProvider() {
    _plants = [
      const Plant(id: 'p1', name: 'Rose Bush', category: 'Flowers', location: 'Greenhouse A', quantity: 248),
      const Plant(id: 'p2', name: 'Lavender', category: 'Herbs', location: 'Greenhouse B', quantity: 156),
      const Plant(id: 'p3', name: 'Monstera', category: 'Indoor', location: 'Shade House', quantity: 89),
      const Plant(id: 'p4', name: 'Tomato Seedling', category: 'Vegetables', location: 'Greenhouse C', quantity: 320, status: PlantStatus.needsAttention),
    ];
  }

  late final List<Plant> _plants;
  final List<CountEntry> _entries = [];

  List<Plant> get plants => List.unmodifiable(_plants);
  List<CountEntry> get entries => List.unmodifiable(_entries);

  int get totalPlants => _plants.fold(0, (sum, plant) => sum + plant.quantity);
  int get needsAttention => _plants.where((plant) => plant.status == PlantStatus.needsAttention).length;

  void addPlant(Plant plant) {
    _plants = [..._plants, plant];
    notifyListeners();
  }

  void updateQuantity(String plantId, int quantity) {
    _plants = _plants.map((plant) {
      if (plant.id != plantId) return plant;
      return plant.copyWith(quantity: quantity);
    }).toList();
    notifyListeners();
  }

  void recordCount(Plant plant, int quantity) {
    updateQuantity(plant.id, quantity);
    _entries.insert(
      0,
      CountEntry(
        id: 'c${_entries.length + 1}',
        plantId: plant.id,
        plantName: plant.name,
        quantity: quantity,
        recordedAt: DateTime.now(),
      ),
    );
  }
}

class NurseryScope extends InheritedNotifier<NurseryProvider> {
  const NurseryScope({
    required NurseryProvider provider,
    required super.child,
    super.key,
  }) : super(notifier: provider);

  static NurseryProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NurseryScope>();
    assert(scope != null, 'NurseryScope is required above this widget');
    return scope!.notifier!;
  }
}
