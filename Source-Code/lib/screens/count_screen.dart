import 'package:flutter/material.dart';

import '../providers/nursery_provider.dart';

class CountScreen extends StatefulWidget {
  const CountScreen({super.key});

  @override
  State<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends State<CountScreen> {
  String? _selectedPlantId;
  final _quantityController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final plants = provider.plants;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text('Record a count', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedPlantId,
                  decoration: const InputDecoration(
                    labelText: 'Plant',
                    prefixIcon: Icon(Icons.local_florist_outlined),
                  ),
                  items: [
                    for (final plant in plants)
                      DropdownMenuItem(value: plant.id, child: Text(plant.name)),
                  ],
                  onChanged: (value) => setState(() => _selectedPlantId = value),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Count quantity',
                    prefixIcon: Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    final quantity = int.tryParse(_quantityController.text);
                    final matches = plants.where((item) => item.id == _selectedPlantId);
                    final plant = matches.isEmpty ? null : matches.first;
                    if (plant == null || quantity == null || quantity < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Select a plant and enter a valid quantity')),
                      );
                      return;
                    }
                    provider.recordCount(plant, quantity);
                    _quantityController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${plant.name} updated to $quantity plants')),
                    );
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Save count'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
