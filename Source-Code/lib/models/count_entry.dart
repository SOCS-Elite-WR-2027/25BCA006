enum StockTransactionType {
  opening,
  addition,
  sale,
  adjustment;

  String get label {
    switch (this) {
      case StockTransactionType.opening:
        return 'Opening stock';
      case StockTransactionType.addition:
        return 'Propagation added';
      case StockTransactionType.sale:
        return 'Customer sale';
      case StockTransactionType.adjustment:
        return 'Physical count';
    }
  }

  static StockTransactionType fromName(String? value) {
    return StockTransactionType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => StockTransactionType.adjustment,
    );
  }
}

class CountEntry {
  const CountEntry({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.type,
    required this.delta,
    required this.previousQuantity,
    required this.resultingQuantity,
    required this.recordedAt,
    this.note = '',
  });

  final String id;
  final String plantId;
  final String plantName;
  final StockTransactionType type;
  final int delta;
  final int previousQuantity;
  final int resultingQuantity;
  final DateTime recordedAt;
  final String note;

  /// Alias retained for convenience when displaying the remaining stock after the entry.
  int get quantity => resultingQuantity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'type': type.name,
      'delta': delta,
      'previousQuantity': previousQuantity,
      'resultingQuantity': resultingQuantity,
      'recordedAt': recordedAt.toIso8601String(),
      'note': note,
    };
  }

  factory CountEntry.fromJson(Map<String, dynamic> json) {
    final resulting = (json['resultingQuantity'] as num?)?.toInt() ??
        (json['quantity'] as num?)?.toInt() ??
        0;
    final previous = (json['previousQuantity'] as num?)?.toInt() ?? resulting;
    final delta = (json['delta'] as num?)?.toInt() ?? (resulting - previous);
    return CountEntry(
      id: json['id'] as String? ?? '',
      plantId: json['plantId'] as String? ?? '',
      plantName: json['plantName'] as String? ?? '',
      type: StockTransactionType.fromName(json['type'] as String?),
      delta: delta,
      previousQuantity: previous,
      resultingQuantity: resulting,
      recordedAt: DateTime.tryParse(json['recordedAt'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
