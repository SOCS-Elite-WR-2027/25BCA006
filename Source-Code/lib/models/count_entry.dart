class CountEntry {
  const CountEntry({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.quantity,
    required this.recordedAt,
  });

  final String id;
  final String plantId;
  final String plantName;
  final int quantity;
  final DateTime recordedAt;
}
