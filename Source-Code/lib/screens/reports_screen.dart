import 'package:flutter/material.dart';

import '../providers/nursery_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Count history', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (provider.entries.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.history, size: 48),
                  SizedBox(height: 12),
                  Text('No count entries yet'),
                ],
              ),
            ),
          )
        else
          for (final entry in provider.entries)
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
                title: Text(entry.plantName),
                subtitle: Text(_formatDate(entry.recordedAt)),
                trailing: Text('${entry.quantity}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ),
      ],
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
