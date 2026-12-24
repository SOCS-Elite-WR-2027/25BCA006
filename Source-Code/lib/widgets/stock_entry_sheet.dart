import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import '../models/plant.dart';
import '../providers/nursery_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class StockEntrySheet extends StatefulWidget {
  const StockEntrySheet({
    required this.plant,
    this.initialMode = StockTransactionType.addition,
    super.key,
  });

  final Plant plant;
  final StockTransactionType initialMode;

  static Future<void> show(
    BuildContext context, {
    required Plant plant,
    StockTransactionType initialMode = StockTransactionType.addition,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => StockEntrySheet(
        plant: plant,
        initialMode: initialMode,
      ),
    );
  }

  @override
  State<StockEntrySheet> createState() => _StockEntrySheetState();
}

class _StockEntrySheetState extends State<StockEntrySheet> {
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
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? _previewStock(Plant current) {
    final value = int.tryParse(_quantityController.text.trim());
    if (value == null) return null;
    switch (_mode) {
      case StockTransactionType.addition:
        return value > 0 ? current.quantity + value : null;
      case StockTransactionType.sale:
        return value > 0 ? current.quantity - value : null;
      case StockTransactionType.adjustment:
        return value >= 0 ? value : null;
      case StockTransactionType.opening:
        return value >= 0 ? value : null;
    }
  }

  void _applyQuickAmount(int amount) {
    if (_mode == StockTransactionType.adjustment) {
      _quantityController.text = '$amount';
      return;
    }
    final existing = int.tryParse(_quantityController.text.trim()) ?? 0;
    _quantityController.text = '${existing + amount}';
  }

  void _submit(Plant current) {
    final provider = NurseryScope.of(context);
    final amount = int.tryParse(_quantityController.text.trim());
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid whole number.')),
      );
      return;
    }

    final result = switch (_mode) {
      StockTransactionType.addition => provider.recordAddition(
          current.id,
          amount,
          note: _noteController.text,
        ),
      StockTransactionType.sale => provider.recordSale(
          current.id,
          amount,
          note: _noteController.text,
        ),
      StockTransactionType.adjustment || StockTransactionType.opening =>
        provider.recordPhysicalCount(
          current.id,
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

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = NurseryScope.of(context);
    final current = provider.findPlantById(widget.plant.id) ?? widget.plant;
    final preview = _previewStock(current);
    final willOversell =
        _mode == StockTransactionType.sale && preview != null && preview < 0;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final accentColor = switch (_mode) {
      StockTransactionType.addition => AppColors.green,
      StockTransactionType.sale => AppColors.coral,
      StockTransactionType.adjustment ||
      StockTransactionType.opening =>
        AppColors.blue,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              current.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              'Current stock: ${Formatters.saplings(current.quantity)} • ${current.location}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SegmentedButton<StockTransactionType>(
              segments: const [
                ButtonSegment(
                  value: StockTransactionType.addition,
                  icon: Icon(Icons.add),
                  label: Text('Add'),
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
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: switch (_mode) {
                  StockTransactionType.addition => 'Quantity to add',
                  StockTransactionType.sale => 'Quantity sold',
                  StockTransactionType.adjustment ||
                  StockTransactionType.opening =>
                    'Actual counted stock',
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
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note (optional)',
                hintText: switch (_mode) {
                  StockTransactionType.addition => 'e.g., Graft batch from bed 2',
                  StockTransactionType.sale => 'e.g., Walk-in customer',
                  StockTransactionType.adjustment ||
                  StockTransactionType.opening =>
                    'e.g., Weekly audit count',
                },
                prefixIcon: const Icon(Icons.notes_outlined),
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: 12),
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
                          ? 'Insufficient stock'
                          : 'Remaining after save',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: willOversell ? AppColors.coral : accentColor,
                      ),
                    ),
                    Text(
                      '${current.quantity} → $preview',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: willOversell ? AppColors.coral : accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: accentColor),
              onPressed: willOversell ? null : () => _submit(current),
              icon: const Icon(Icons.check),
              label: Text(
                switch (_mode) {
                  StockTransactionType.addition => 'Record addition',
                  StockTransactionType.sale => 'Record sale',
                  StockTransactionType.adjustment ||
                  StockTransactionType.opening =>
                    'Save count',
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
