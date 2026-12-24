import '../models/count_entry.dart';
import '../models/plant.dart';

class NurseryRepository {
  NurseryRepository({List<Plant>? initialPlants})
      : plants = initialPlants ?? const [];

  final List<Plant> plants;
  final List<CountEntry> entries = [];

  void recordCount(Plant plant, int quantity) {
    entries.insert(
      0,
      CountEntry(
        id: 'count-${entries.length + 1}',
        plantId: plant.id,
        plantName: plant.name,
        quantity: quantity,
        recordedAt: DateTime.now(),
      ),
    );
  }
}
