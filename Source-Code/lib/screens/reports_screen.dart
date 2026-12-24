import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../providers/nursery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  StockTransactionType? _filterType;

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final entries = _filterType == null
        ? provider.entries
        : provider.entries.where((entry) => entry.type == _filterType).toList();
    final totalStock = provider.totalPlants;
    final sortedPlants = [...provider.plants]
      ..sort((a, b) => b.quantity.compareTo(a.quantity));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Reports & history',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 680 ? 3 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                SummaryCard(
                  title: 'Propagation added',
                  value: '+${provider.totalAdditions}',
                  icon: Icons.add_circle_outline,
                  color: AppColors.green,
                ),
                SummaryCard(
                  title: 'Customer sales',
                  value: '${provider.totalSales}',
                  icon: Icons.remove_circle_outline,
                  color: AppColors.coral,
                ),
                SummaryCard(
                  title: 'Remaining stock',
                  value: '$totalStock',
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.teal,
                ),
              ],
            );
          },
        ),
        if (sortedPlants.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Stock by variety',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant.withAlpha(120),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final plant in sortedPlants) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            plant.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '${plant.quantity} saplings',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: plant.isLowStock || plant.isOutOfStock
                                ? AppColors.amber
                                : AppColors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: totalStock == 0 ? 0 : plant.quantity / totalStock,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                      color: plant.isOutOfStock
                          ? AppColors.coral
                          : plant.isLowStock
                              ? AppColors.amber
                              : AppColors.green,
                    ),
                    if (plant.id != sortedPlants.last.id)
                      const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Movement ledger',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All', null),
              const SizedBox(width: 8),
              _buildFilterChip('Additions', StockTransactionType.addition),
              const SizedBox(width: 8),
              _buildFilterChip('Sales', StockTransactionType.sale),
              const SizedBox(width: 8),
              _buildFilterChip('Counts', StockTransactionType.adjustment),
              const SizedBox(width: 8),
              _buildFilterChip('Opening', StockTransactionType.opening),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          const Card(
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(Icons.history, size: 44),
                  SizedBox(height: 10),
                  Text('No matching stock entries yet'),
                ],
              ),
            ),
          )
        else
          for (final entry in entries) TransactionTile(entry: entry),
      ],
    );
  }

  Widget _buildFilterChip(String label, StockTransactionType? type) {
    return FilterChip(
      label: Text(label),
      selected: _filterType == type,
      onSelected: (_) => setState(() => _filterType = type),
    );
  }
}
