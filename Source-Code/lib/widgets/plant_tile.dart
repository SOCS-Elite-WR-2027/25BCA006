import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../theme/app_theme.dart';

class PlantTile extends StatelessWidget {
  const PlantTile({
    required this.plant,
    this.onTap,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final Plant plant;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = switch (plant.status) {
      PlantStatus.healthy => AppColors.green,
      PlantStatus.needsAttention => AppColors.amber,
      PlantStatus.readyForSale => AppColors.blue,
    };

    final stockBadgeColor = plant.isOutOfStock
        ? AppColors.coral
        : plant.isLowStock
            ? AppColors.amber
            : statusColor;

    final stockLabel = plant.isOutOfStock
        ? 'Out of stock'
        : plant.isLowStock
            ? 'Low stock'
            : plant.status.label;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: (plant.isOutOfStock || plant.isLowStock)
              ? stockBadgeColor.withAlpha(90)
              : Theme.of(context).colorScheme.outlineVariant.withAlpha(120),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: stockBadgeColor.withAlpha(32),
                child: Icon(Icons.local_florist, color: stockBadgeColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${plant.category} • ${plant.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: stockBadgeColor.withAlpha(28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        stockLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: stockBadgeColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${plant.quantity}',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: plant.isOutOfStock ? AppColors.coral : null,
                    ),
                  ),
                  Text('remaining', style: textTheme.labelSmall),
                ],
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'Variety options',
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit variety'),
                        ),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.delete_outline, color: AppColors.coral),
                          title: Text('Delete variety'),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
