import 'package:flutter/material.dart';

import '../models/plant.dart';

class PlantTile extends StatelessWidget {
  const PlantTile({required this.plant, this.onTap, super.key});

  final Plant plant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (plant.status) {
      PlantStatus.healthy => Colors.green,
      PlantStatus.needsAttention => Colors.orange,
      PlantStatus.readyForSale => Colors.blue,
    };

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.12),
          child: Icon(Icons.local_florist, color: statusColor),
        ),
        title: Text(plant.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${plant.category} • ${plant.location}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${plant.quantity}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Text('plants', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
