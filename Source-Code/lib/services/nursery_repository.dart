import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/count_entry.dart';
import '../models/plant.dart';

class NurserySnapshot {
  const NurserySnapshot({
    required this.plants,
    required this.entries,
  });

  final List<Plant> plants;
  final List<CountEntry> entries;

  Map<String, dynamic> toJson() {
    return {
      'plants': plants.map((item) => item.toJson()).toList(),
      'entries': entries.map((item) => item.toJson()).toList(),
    };
  }

  factory NurserySnapshot.fromJson(Map<String, dynamic> json) {
    final rawPlants = (json['plants'] as List<dynamic>? ?? const []);
    final rawEntries = (json['entries'] as List<dynamic>? ?? const []);
    return NurserySnapshot(
      plants: rawPlants
          .whereType<Map<String, dynamic>>()
          .map(Plant.fromJson)
          .toList(),
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(CountEntry.fromJson)
          .toList(),
    );
  }
}

abstract class NurseryStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class SharedPreferencesNurseryStorage implements NurseryStorage {
  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<String?> read(String key) async {
    final prefs = await _prefs();
    return prefs.getString(key);
  }

  @override
  Future<void> write(String key, String value) async {
    final prefs = await _prefs();
    await prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await _prefs();
    await prefs.remove(key);
  }
}

class InMemoryNurseryStorage implements NurseryStorage {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

class NurseryRepository {
  NurseryRepository({NurseryStorage? storage})
      : _storage = storage ?? SharedPreferencesNurseryStorage();

  static const String storageKey = 'nursery_plant_count_snapshot_v1';

  final NurseryStorage _storage;

  Future<NurserySnapshot> load() async {
    final raw = await _storage.read(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedSnapshot();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return NurserySnapshot.fromJson(decoded);
      }
      return seedSnapshot();
    } catch (_) {
      return seedSnapshot();
    }
  }

  Future<void> save(NurserySnapshot snapshot) async {
    final encoded = jsonEncode(snapshot.toJson());
    await _storage.write(storageKey, encoded);
  }

  Future<void> clear() async {
    await _storage.remove(storageKey);
  }

  static NurserySnapshot seedSnapshot() {
    final now = DateTime.now();
    final plants = [
      Plant(
        id: 'p1',
        name: 'Rose Bush',
        category: 'Flowers',
        location: 'Greenhouse A',
        quantity: 248,
        lowStockThreshold: 40,
        status: PlantStatus.readyForSale,
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      Plant(
        id: 'p2',
        name: 'Lavender',
        category: 'Herbs',
        location: 'Greenhouse B',
        quantity: 156,
        lowStockThreshold: 30,
        status: PlantStatus.healthy,
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      Plant(
        id: 'p3',
        name: 'Mango Graft',
        category: 'Fruit Trees',
        location: 'Shade House 1',
        quantity: 18,
        lowStockThreshold: 25,
        status: PlantStatus.readyForSale,
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      Plant(
        id: 'p4',
        name: 'Tomato Seedling',
        category: 'Vegetables',
        location: 'Greenhouse C',
        quantity: 320,
        lowStockThreshold: 50,
        status: PlantStatus.needsAttention,
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      Plant(
        id: 'p5',
        name: 'Neem Sapling',
        category: 'Shade Trees',
        location: 'Open Yard B',
        quantity: 94,
        lowStockThreshold: 20,
        status: PlantStatus.healthy,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Plant(
        id: 'p6',
        name: 'Jasmine Cutting',
        category: 'Flowers',
        location: 'Shade House 2',
        quantity: 12,
        lowStockThreshold: 20,
        status: PlantStatus.needsAttention,
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
    ];

    final entries = [
      CountEntry(
        id: 'tx-1004',
        plantId: 'p4',
        plantName: 'Tomato Seedling',
        type: StockTransactionType.addition,
        delta: 120,
        previousQuantity: 200,
        resultingQuantity: 320,
        note: 'Tray batch propagation',
        recordedAt: now.subtract(const Duration(hours: 1)),
      ),
      CountEntry(
        id: 'tx-1003',
        plantId: 'p3',
        plantName: 'Mango Graft',
        type: StockTransactionType.sale,
        delta: -12,
        previousQuantity: 30,
        resultingQuantity: 18,
        note: 'Farm order #204',
        recordedAt: now.subtract(const Duration(hours: 3)),
      ),
      CountEntry(
        id: 'tx-1002',
        plantId: 'p1',
        plantName: 'Rose Bush',
        type: StockTransactionType.addition,
        delta: 48,
        previousQuantity: 200,
        resultingQuantity: 248,
        note: 'Morning propagation transfer',
        recordedAt: now.subtract(const Duration(hours: 5)),
      ),
      CountEntry(
        id: 'tx-1001',
        plantId: 'p6',
        plantName: 'Jasmine Cutting',
        type: StockTransactionType.sale,
        delta: -18,
        previousQuantity: 30,
        resultingQuantity: 12,
        note: 'Retail customer purchase',
        recordedAt: now.subtract(const Duration(hours: 6)),
      ),
    ];

    return NurserySnapshot(plants: plants, entries: entries);
  }
}
