import 'dart:async';

import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../models/plant.dart';
import '../services/nursery_repository.dart';

class StockOperationResult {
  const StockOperationResult.success(this.message, {this.entry})
      : ok = true;

  const StockOperationResult.failure(this.message)
      : ok = false,
        entry = null;

  final bool ok;
  final String message;
  final CountEntry? entry;
}

class NurseryProvider extends ChangeNotifier {
  NurseryProvider({
    NurseryRepository? repository,
    List<Plant>? initialPlants,
    List<CountEntry>? initialEntries,
    this.autoLoad = false,
  }) : _repository = repository ?? NurseryRepository(storage: InMemoryNurseryStorage()) {
    if (initialPlants != null || initialEntries != null) {
      _plants = List<Plant>.from(initialPlants ?? const []);
      _entries = List<CountEntry>.from(initialEntries ?? const []);
    } else {
      final seed = NurseryRepository.seedSnapshot();
      _plants = List<Plant>.from(seed.plants);
      _entries = List<CountEntry>.from(seed.entries);
    }
    _seedSequence();
    if (autoLoad) {
      unawaited(initialize());
    }
  }

  final NurseryRepository _repository;
  final bool autoLoad;

  late List<Plant> _plants;
  late List<CountEntry> _entries;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = false;
  int _sequence = 1;

  List<Plant> get plants => List.unmodifiable(_plants);
  List<CountEntry> get entries => List.unmodifiable(_entries);
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  int get totalPlants => _plants.fold(0, (sum, plant) => sum + plant.quantity);
  int get totalVarieties => _plants.length;
  int get needsAttention =>
      _plants.where((plant) => plant.status == PlantStatus.needsAttention).length;
  int get lowStockCount =>
      _plants.where((plant) => plant.isLowStock || plant.isOutOfStock).length;
  int get outOfStockCount =>
      _plants.where((plant) => plant.isOutOfStock).length;

  int get totalAdditions => _entries
      .where((entry) => entry.type == StockTransactionType.addition)
      .fold(0, (sum, entry) => sum + entry.delta);

  int get totalSales => _entries
      .where((entry) => entry.type == StockTransactionType.sale)
      .fold(0, (sum, entry) => sum + entry.delta.abs());

  List<Plant> get lowStockPlants => _plants
      .where((plant) => plant.isLowStock || plant.isOutOfStock)
      .toList()
    ..sort((a, b) => a.quantity.compareTo(b.quantity));

  Plant? findPlantById(String id) {
    for (final plant in _plants) {
      if (plant.id == id) return plant;
    }
    return null;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _repository.load();
      _plants = List<Plant>.from(snapshot.plants);
      _entries = List<CountEntry>.from(snapshot.entries);
      _seedSequence();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cycleThemeMode() {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
        break;
    }
    notifyListeners();
  }

  StockOperationResult addVariety({
    required String name,
    required String category,
    required String location,
    required int quantity,
    int lowStockThreshold = 25,
    PlantStatus status = PlantStatus.healthy,
    String note = '',
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return const StockOperationResult.failure('Variety name is required.');
    }
    if (quantity < 0) {
      return const StockOperationResult.failure('Opening quantity cannot be negative.');
    }
    if (lowStockThreshold < 0) {
      return const StockOperationResult.failure('Low-stock alert cannot be negative.');
    }
    final duplicate = _plants.any(
      (plant) => plant.name.toLowerCase() == cleanName.toLowerCase(),
    );
    if (duplicate) {
      return StockOperationResult.failure('$cleanName already exists in inventory.');
    }

    final now = DateTime.now();
    final plant = Plant(
      id: _nextId('p'),
      name: cleanName,
      category: category.trim().isEmpty ? 'Other' : category.trim(),
      location: location.trim().isEmpty ? 'Nursery' : location.trim(),
      quantity: quantity,
      lowStockThreshold: lowStockThreshold,
      status: status,
      updatedAt: now,
    );

    _plants = [..._plants, plant];

    final entry = CountEntry(
      id: _nextId('tx'),
      plantId: plant.id,
      plantName: plant.name,
      type: StockTransactionType.opening,
      delta: quantity,
      previousQuantity: 0,
      resultingQuantity: quantity,
      note: note.trim().isEmpty ? 'New variety added' : note.trim(),
      recordedAt: now,
    );
    _entries = [entry, ..._entries];
    _persist();
    notifyListeners();
    return StockOperationResult.success(
      'Added ${plant.name} with $quantity saplings.',
      entry: entry,
    );
  }

  StockOperationResult updateVariety({
    required String plantId,
    required String name,
    required String category,
    required String location,
    required int lowStockThreshold,
    required PlantStatus status,
  }) {
    final existing = findPlantById(plantId);
    if (existing == null) {
      return const StockOperationResult.failure('Plant variety not found.');
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return const StockOperationResult.failure('Variety name is required.');
    }
    if (lowStockThreshold < 0) {
      return const StockOperationResult.failure('Low-stock alert cannot be negative.');
    }
    final duplicate = _plants.any(
      (plant) =>
          plant.id != plantId &&
          plant.name.toLowerCase() == cleanName.toLowerCase(),
    );
    if (duplicate) {
      return StockOperationResult.failure('$cleanName already exists in inventory.');
    }

    final updated = existing.copyWith(
      name: cleanName,
      category: category.trim().isEmpty ? existing.category : category.trim(),
      location: location.trim().isEmpty ? existing.location : location.trim(),
      lowStockThreshold: lowStockThreshold,
      status: status,
      updatedAt: DateTime.now(),
    );

    _plants = _plants.map((item) => item.id == plantId ? updated : item).toList();
    _persist();
    notifyListeners();
    return StockOperationResult.success('Updated ${updated.name}.');
  }

  void deleteVariety(String plantId) {
    _plants = _plants.where((plant) => plant.id != plantId).toList();
    _persist();
    notifyListeners();
  }

  StockOperationResult recordAddition(
    String plantId,
    int amount, {
    String note = '',
  }) {
    final plant = findPlantById(plantId);
    if (plant == null) {
      return const StockOperationResult.failure('Select a plant variety first.');
    }
    if (amount <= 0) {
      return const StockOperationResult.failure('Addition quantity must be greater than 0.');
    }

    return _applyStockChange(
      plant: plant,
      type: StockTransactionType.addition,
      newQuantity: plant.quantity + amount,
      delta: amount,
      note: note.trim().isEmpty ? 'Propagation addition' : note.trim(),
      successMessage:
          'Added $amount to ${plant.name}. Remaining: ${plant.quantity + amount}.',
    );
  }

  StockOperationResult recordSale(
    String plantId,
    int amount, {
    String note = '',
  }) {
    final plant = findPlantById(plantId);
    if (plant == null) {
      return const StockOperationResult.failure('Select a plant variety first.');
    }
    if (amount <= 0) {
      return const StockOperationResult.failure('Sale quantity must be greater than 0.');
    }
    if (amount > plant.quantity) {
      return StockOperationResult.failure(
        'Cannot sell $amount of ${plant.name}. Only ${plant.quantity} in stock.',
      );
    }

    final remaining = plant.quantity - amount;
    return _applyStockChange(
      plant: plant,
      type: StockTransactionType.sale,
      newQuantity: remaining,
      delta: -amount,
      note: note.trim().isEmpty ? 'Customer sale' : note.trim(),
      successMessage:
          'Sold $amount of ${plant.name}. Remaining: $remaining.',
    );
  }

  StockOperationResult recordPhysicalCount(
    String plantId,
    int actualQuantity, {
    String note = '',
  }) {
    final plant = findPlantById(plantId);
    if (plant == null) {
      return const StockOperationResult.failure('Select a plant variety first.');
    }
    if (actualQuantity < 0) {
      return const StockOperationResult.failure('Stock count cannot be negative.');
    }

    final delta = actualQuantity - plant.quantity;
    return _applyStockChange(
      plant: plant,
      type: StockTransactionType.adjustment,
      newQuantity: actualQuantity,
      delta: delta,
      note: note.trim().isEmpty ? 'Physical count adjustment' : note.trim(),
      successMessage: '${plant.name} updated to $actualQuantity saplings.',
    );
  }

  /// Convenience wrapper kept for callers passing a [Plant] instance.
  StockOperationResult recordCount(Plant plant, int quantity) {
    return recordPhysicalCount(plant.id, quantity);
  }

  void addPlant(Plant plant) {
    addVariety(
      name: plant.name,
      category: plant.category,
      location: plant.location,
      quantity: plant.quantity,
      lowStockThreshold: plant.lowStockThreshold,
      status: plant.status,
    );
  }

  void updateQuantity(String plantId, int quantity) {
    recordPhysicalCount(plantId, quantity);
  }

  Future<void> resetDemoData() async {
    final seed = NurseryRepository.seedSnapshot();
    _plants = List<Plant>.from(seed.plants);
    _entries = List<CountEntry>.from(seed.entries);
    _seedSequence();
    await _repository.save(NurserySnapshot(plants: _plants, entries: _entries));
    notifyListeners();
  }

  StockOperationResult _applyStockChange({
    required Plant plant,
    required StockTransactionType type,
    required int newQuantity,
    required int delta,
    required String note,
    required String successMessage,
  }) {
    final now = DateTime.now();
    final updatedPlant = plant.copyWith(
      quantity: newQuantity,
      updatedAt: now,
    );
    _plants = _plants.map((item) => item.id == plant.id ? updatedPlant : item).toList();

    final entry = CountEntry(
      id: _nextId('tx'),
      plantId: plant.id,
      plantName: plant.name,
      type: type,
      delta: delta,
      previousQuantity: plant.quantity,
      resultingQuantity: newQuantity,
      note: note,
      recordedAt: now,
    );
    _entries = [entry, ..._entries];
    _persist();
    notifyListeners();
    return StockOperationResult.success(successMessage, entry: entry);
  }

  void _persist() {
    unawaited(_repository.save(NurserySnapshot(plants: _plants, entries: _entries)));
  }

  void _seedSequence() {
    _sequence = _plants.length + _entries.length + 100;
  }

  String _nextId(String prefix) {
    _sequence += 1;
    return '$prefix-$_sequence';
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
