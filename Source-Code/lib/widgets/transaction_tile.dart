import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.entry, super.key});

  final CountEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, color) = switch (entry.type) {
      StockTransactionType.opening => (Icons.flag_outlined, AppColors.teal),
      StockTransactionType.addition => (Icons.add_circle_outline, AppColors.green),
      StockTransactionType.sale => (Icons.remove_circle_outline, AppColors.coral),
      StockTransactionType.adjustment => (Icons.tune, AppColors.blue),
    };

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withAlpha(110),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(28),
          child: Icon(icon, color: color),
        ),
        title: Text(
          entry.plantName,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${entry.type.label} • ${entry.previousQuantity} → ${entry.resultingQuantity}',
              style: textTheme.bodySmall,
            ),
            if (entry.note.isNotEmpty)
              Text(
                entry.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall,
              ),
            Text(
              Formatters.dateTime(entry.recordedAt),
              style: textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formatters.signedCount(entry.delta),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              'bal ${entry.resultingQuantity}',
              style: textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
