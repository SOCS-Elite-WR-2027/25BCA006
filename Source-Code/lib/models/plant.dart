enum PlantStatus {
  healthy,
  needsAttention,
  readyForSale;

  String get label {
    switch (this) {
      case PlantStatus.healthy:
        return 'Healthy';
      case PlantStatus.needsAttention:
        return 'Needs attention';
      case PlantStatus.readyForSale:
        return 'Ready for sale';
    }
  }

  static PlantStatus fromName(String? value) {
    return PlantStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => PlantStatus.healthy,
    );
  }
}

class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.quantity,
    this.lowStockThreshold = 25,
    this.status = PlantStatus.healthy,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String category;
  final String location;
  final int quantity;
  final int lowStockThreshold;
  final PlantStatus status;
  final DateTime? updatedAt;

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= lowStockThreshold;

  Plant copyWith({
    String? id,
    String? name,
    String? category,
    String? location,
    int? quantity,
    int? lowStockThreshold,
    PlantStatus? status,
    DateTime? updatedAt,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'location': location,
      'quantity': quantity,
      'lowStockThreshold': lowStockThreshold,
      'status': status.name,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Plant.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['updatedAt'] as String?;
    return Plant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      location: json['location'] as String? ?? 'Nursery',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 25,
      status: PlantStatus.fromName(json['status'] as String?),
      updatedAt: rawUpdatedAt == null ? null : DateTime.tryParse(rawUpdatedAt),
    );
  }
}
