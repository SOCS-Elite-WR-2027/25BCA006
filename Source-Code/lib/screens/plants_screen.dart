import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../providers/nursery_provider.dart';
import '../widgets/plant_tile.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final plants = provider.plants.where((plant) => plant.name.toLowerCase().contains(_query.toLowerCase())).toList();

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Plants', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SearchBar(
            hintText: 'Search plants',
            leading: const Icon(Icons.search),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: plants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) => PlantTile(plant: plants[index]),
          ),
        ),
      ],
    );
  }
}
