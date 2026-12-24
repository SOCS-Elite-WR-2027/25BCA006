import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../providers/nursery_provider.dart';
import '../widgets/plant_form_sheet.dart';
import '../widgets/plant_tile.dart';
import '../widgets/stock_entry_sheet.dart';

enum _PlantFilter { all, lowStock, healthy, readyForSale, needsAttention }

enum _PlantSort { name, stockHigh, stockLow }

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  String _query = '';
  _PlantFilter _filter = _PlantFilter.all;
  _PlantSort _sort = _PlantSort.name;

  List<Plant> _filteredPlants(List<Plant> source) {
    final normalized = _query.trim().toLowerCase();
    final filtered = source.where((plant) {
      final matchesQuery = normalized.isEmpty ||
          plant.name.toLowerCase().contains(normalized) ||
          plant.category.toLowerCase().contains(normalized) ||
          plant.location.toLowerCase().contains(normalized);
      if (!matchesQuery) return false;

      return switch (_filter) {
        _PlantFilter.all => true,
        _PlantFilter.lowStock => plant.isLowStock || plant.isOutOfStock,
        _PlantFilter.healthy => plant.status == PlantStatus.healthy,
        _PlantFilter.readyForSale => plant.status == PlantStatus.readyForSale,
        _PlantFilter.needsAttention =>
          plant.status == PlantStatus.needsAttention,
      };
    }).toList();

    switch (_sort) {
      case _PlantSort.name:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case _PlantSort.stockHigh:
        filtered.sort((a, b) => b.quantity.compareTo(a.quantity));
        break;
      case _PlantSort.stockLow:
        filtered.sort((a, b) => a.quantity.compareTo(b.quantity));
        break;
    }

    return filtered;
  }

  Future<void> _confirmDelete(BuildContext context, Plant plant) async {
    final provider = NurseryScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete variety?'),
        content: Text(
          'Remove ${plant.name} (${plant.quantity} saplings) from the active nursery list? Past transaction history will stay in Reports.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      provider.deleteVariety(plant.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${plant.name} removed from varieties.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final plants = _filteredPlants(provider.plants);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Plants',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                PopupMenuButton<_PlantSort>(
                  tooltip: 'Sort varieties',
                  icon: const Icon(Icons.sort),
                  initialValue: _sort,
                  onSelected: (value) => setState(() => _sort = value),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _PlantSort.name,
                      child: Text('Sort by name (A–Z)'),
                    ),
                    PopupMenuItem(
                      value: _PlantSort.stockHigh,
                      child: Text('Highest stock first'),
                    ),
                    PopupMenuItem(
                      value: _PlantSort.stockLow,
                      child: Text('Lowest stock first'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchBar(
              hintText: 'Search variety, category, or section',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildChip('All', _PlantFilter.all),
                const SizedBox(width: 8),
                _buildChip('Low stock', _PlantFilter.lowStock),
                const SizedBox(width: 8),
                _buildChip('Ready for sale', _PlantFilter.readyForSale),
                const SizedBox(width: 8),
                _buildChip('Healthy', _PlantFilter.healthy),
                const SizedBox(width: 8),
                _buildChip('Needs attention', _PlantFilter.needsAttention),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: plants.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.eco_outlined, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            provider.plants.isEmpty
                                ? 'No plant varieties added yet.'
                                : 'No varieties match your search or filter.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => PlantFormSheet.show(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Add variety'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                    itemCount: plants.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final plant = plants[index];
                      return PlantTile(
                        plant: plant,
                        onTap: () =>
                            StockEntrySheet.show(context, plant: plant),
                        onEdit: () => PlantFormSheet.show(
                          context,
                          existingPlant: plant,
                        ),
                        onDelete: () => _confirmDelete(context, plant),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => PlantFormSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Add variety'),
      ),
    );
  }

  Widget _buildChip(String label, _PlantFilter value) {
    return FilterChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}
