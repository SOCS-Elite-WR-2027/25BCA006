import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../providers/nursery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_form_sheet.dart';
import '../widgets/plant_tile.dart';
import '../widgets/stock_entry_sheet.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    this.onOpenPlants,
    this.onOpenAddition,
    this.onOpenSale,
    this.onOpenReports,
    super.key,
  });

  final VoidCallback? onOpenPlants;
  final VoidCallback? onOpenAddition;
  final VoidCallback? onOpenSale;
  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final lowStock = provider.lowStockPlants;
    final themeIcon = switch (provider.themeMode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Good morning'),
          actions: [
            IconButton(
              tooltip: 'Switch theme',
              onPressed: provider.cycleThemeMode,
              icon: Icon(themeIcon),
            ),
            IconButton(
              tooltip: 'Add variety',
              onPressed: () => PlantFormSheet.show(context),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => PlantFormSheet.show(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add variety'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onOpenAddition,
                  icon: const Icon(Icons.add_box_outlined),
                  label: const Text('Add stock'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onOpenSale,
                  icon: const Icon(Icons.sell_outlined),
                  label: const Text('Record sale'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 680 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: columns == 4 ? 1.25 : 1.38,
                  children: [
                    SummaryCard(
                      title: 'Remaining stock',
                      value: '${provider.totalPlants}',
                      icon: Icons.eco,
                      color: AppColors.green,
                      subtitle: '${provider.totalVarieties} varieties',
                    ),
                    SummaryCard(
                      title: 'Total added',
                      value: '+${provider.totalAdditions}',
                      icon: Icons.trending_up,
                      color: AppColors.teal,
                      subtitle: 'Propagation',
                    ),
                    SummaryCard(
                      title: 'Total sold',
                      value: '${provider.totalSales}',
                      icon: Icons.shopping_bag_outlined,
                      color: AppColors.coral,
                      subtitle: 'Sales',
                    ),
                    SummaryCard(
                      title: 'Low stock',
                      value: '${provider.lowStockCount}',
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.amber,
                      subtitle: '${provider.needsAttention} flagged',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (lowStock.isNotEmpty) ...[
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Restock alerts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: lowStock.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final plant = lowStock[index];
                return PlantTile(
                  plant: plant,
                  onTap: () => StockEntrySheet.show(
                    context,
                    plant: plant,
                    initialMode: StockTransactionType.addition,
                  ),
                );
              },
            ),
          ),
        ],
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Remaining stock by variety',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                if (onOpenPlants != null)
                  TextButton(
                    onPressed: onOpenPlants,
                    child: const Text('See all'),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.separated(
            itemCount: provider.plants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final plant = provider.plants[index];
              return PlantTile(
                plant: plant,
                onTap: () => StockEntrySheet.show(context, plant: plant),
                onEdit: () =>
                    PlantFormSheet.show(context, existingPlant: plant),
              );
            },
          ),
        ),
      ],
    );
  }
}
