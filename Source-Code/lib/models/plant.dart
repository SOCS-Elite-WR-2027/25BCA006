enum PlantStatus { healthy, needsAttention, readyForSale }

class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.quantity,
    this.status = PlantStatus.healthy,
  });

  final String id;
  final String name;
  final String category;
  final String location;
  final int quantity;
  final PlantStatus status;

  Plant copyWith({
    String? name,
    String? category,
    String? location,
    int? quantity,
    PlantStatus? status,
  }) {
    return Plant(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
    );
  }
}
