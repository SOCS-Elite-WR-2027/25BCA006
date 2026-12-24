import 'package:flutter/material.dart';

import '../providers/nursery_provider.dart';
import '../widgets/plant_tile.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Good morning'),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {},
              icon: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 600 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    SummaryCard(title: 'Total plants', value: '${provider.totalPlants}', icon: Icons.eco, color: Colors.green),
                    SummaryCard(title: 'Plant varieties', value: '${provider.plants.length}', icon: Icons.category_outlined, color: Colors.teal),
                    SummaryCard(title: 'Need attention', value: '${provider.needsAttention}', icon: Icons.warning_amber, color: Colors.orange),
                  ],
                );
              },
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Text('Plant overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.separated(
            itemCount: provider.plants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) => PlantTile(plant: provider.plants[index]),
          ),
        ),
      ],
    );
  }
}
