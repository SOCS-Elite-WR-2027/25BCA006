import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../models/plant.dart';
import '../providers/nursery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_tile.dart';

class CountScreen extends StatefulWidget {
  const CountScreen({
    this.initialMode = StockTransactionType.addition,
    this.modeToken = 0,
    super.key,
  });

  final StockTransactionType initialMode;
  final int modeToken;

  @override
  State<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends State<CountScreen> {
  String? _selectedPlantId;
  late StockTransactionType _mode;
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode == StockTransactionType.opening
        ? StockTransactionType.addition
        : widget.initialMode;
    _quantityController.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant CountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.modeToken != widget.modeToken) {
      _mode = widget.initialMode == StockTransactionType.opening
          ? StockTransactionType.addition
          : widget.initialMode;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? _previewStock(Plant? plant) {
    if (plant == null) return null;
    final amount = int.tryParse(_quantityController.text.trim());
    if (amount == null) return null;
    switch (_mode) {
      case StockTransactionType.addition:
        return amount > 0 ? plant.quantity + amount : null;
      case StockTransactionType.sale:
        return amount > 0 ? plant.quantity - amount : null;
      case StockTransactionType.adjustment:
      case StockTransactionType.opening:
        return amount >= 0 ? amount : null;
    }
  }

  void _applyQuickAmount(int amount) {
    if (_mode == StockTransactionType.adjustment) {
      _quantityController.text = '$amount';
      return;
    }
    final current = int.tryParse(_quantityController.text.trim()) ?? 0;
    _quantityController.text = '${current + amount}';
  }

  void _save(NurseryProvider provider, Plant? selected) {
    final amount = int.tryParse(_quantityController.text.trim());
    if (selected == null || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a variety and enter a valid quantity.'),
        ),
      );
      return;
    }

    final result = switch (_mode) {
      StockTransactionType.addition => provider.recordAddition(
          selected.id,
          amount,
          note: _noteController.text,
        ),
      StockTransactionType.sale => provider.recordSale(
          selected.id,
          amount,
          note: _noteController.text,
        ),
      StockTransactionType.adjustment || StockTransactionType.opening =>
        provider.recordPhysicalCount(
          selected.id,
          amount,
          note: _noteController.text,
        ),
    };

    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      return;
    }

    _quantityController.clear();
    _noteController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final plants = provider.plants;
    final selectedPlant =
        _selectedPlantId == null ? null : provider.findPlantById(_selectedPlantId!);
    final effectivePlantId = selectedPlant?.id;
    final preview = _previewStock(selectedPlant);
    final willOversell =
        _mode == StockTransactionType.sale && preview != null && preview < 0;

    final accentColor = switch (_mode) {
      StockTransactionType.addition => AppColors.green,
      StockTransactionType.sale => AppColors.coral,
      StockTransactionType.adjustment ||
      StockTransactionType.opening =>
        AppColors.blue,
    };

    final recent = provider.entries.take(5).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Text(
            'Record stock movement',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          'Log propagation additions, customer sales, or physical count adjustments.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant.withAlpha(120),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<StockTransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: StockTransactionType.addition,
                      icon: Icon(Icons.add),
                      label: Text('Addition'),
                    ),
                    ButtonSegment(
                      value: StockTransactionType.sale,
                      icon: Icon(Icons.sell_outlined),
                      label: Text('Sale'),
                    ),
                    ButtonSegment(
                      value: StockTransactionType.adjustment,
                      icon: Icon(Icons.tune),
                      label: Text('Count'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() => _mode = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: effectivePlantId,
                  decoration: const InputDecoration(
                    labelText: 'Plant variety',
                    prefixIcon: Icon(Icons.local_florist_outlined),
                  ),
                  items: [
                    for (final plant in plants)
                      DropdownMenuItem(
                        value: plant.id,
                        child: Text('${plant.name} (${plant.quantity} left)'),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selectedPlantId = value),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: switch (_mode) {
                      StockTransactionType.addition => 'Saplings added',
                      StockTransactionType.sale => 'Saplings sold',
                      StockTransactionType.adjustment ||
                      StockTransactionType.opening =>
                        'Counted remaining stock',
                    },
                    prefixIcon: const Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amount in const [5, 10, 25, 50])
                      ActionChip(
                        label: Text(
                          _mode == StockTransactionType.adjustment
                              ? '$amount'
                              : '+$amount',
                        ),
                        onPressed: () => _applyQuickAmount(amount),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: switch (_mode) {
                      StockTransactionType.addition => 'e.g., Seed tray batch',
                      StockTransactionType.sale => 'e.g., Customer order #105',
                      StockTransactionType.adjustment ||
                      StockTransactionType.opening =>
                        'e.g., Evening shelf count',
                    },
                    prefixIcon: const Icon(Icons.notes_outlined),
                  ),
                ),
                if (selectedPlant != null && preview != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (willOversell ? AppColors.coral : accentColor)
                          .withAlpha(22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (willOversell ? AppColors.coral : accentColor)
                            .withAlpha(70),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          willOversell
                              ? 'Exceeds available stock'
                              : 'Remaining stock',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: willOversell ? AppColors.coral : accentColor,
                          ),
                        ),
                        Text(
                          '${selectedPlant.quantity} → $preview',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: willOversell ? AppColors.coral : accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accentColor),
                  onPressed:
                      willOversell ? null : () => _save(provider, selectedPlant),
                  icon: const Icon(Icons.check),
                  label: Text(
                    switch (_mode) {
                      StockTransactionType.addition => 'Save addition',
                      StockTransactionType.sale => 'Save sale',
                      StockTransactionType.adjustment ||
                      StockTransactionType.opening =>
                        'Save count',
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text(
            'Recent activity',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final entry in recent) TransactionTile(entry: entry),
        ],
      ],
    );
  }
}
