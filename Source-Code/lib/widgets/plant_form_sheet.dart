import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../providers/nursery_provider.dart';

const List<String> kPlantCategories = [
  'Flowers',
  'Fruit Trees',
  'Vegetables',
  'Herbs',
  'Shade Trees',
  'Indoor',
  'Ornamental',
  'Other',
];

class PlantFormSheet extends StatefulWidget {
  const PlantFormSheet({this.existingPlant, super.key});

  final Plant? existingPlant;

  static Future<void> show(BuildContext context, {Plant? existingPlant}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PlantFormSheet(existingPlant: existingPlant),
    );
  }

  @override
  State<PlantFormSheet> createState() => _PlantFormSheetState();
}

class _PlantFormSheetState extends State<PlantFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _quantityController;
  late final TextEditingController _thresholdController;
  late String _category;
  late PlantStatus _status;

  bool get _isEditing => widget.existingPlant != null;

  @override
  void initState() {
    super.initState();
    final plant = widget.existingPlant;
    _nameController = TextEditingController(text: plant?.name ?? '');
    _locationController = TextEditingController(text: plant?.location ?? '');
    _quantityController = TextEditingController(
      text: plant == null ? '' : '${plant.quantity}',
    );
    _thresholdController = TextEditingController(
      text: '${plant?.lowStockThreshold ?? 25}',
    );
    _category = plant != null && kPlantCategories.contains(plant.category)
        ? plant.category
        : kPlantCategories.first;
    _status = plant?.status ?? PlantStatus.healthy;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _quantityController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = NurseryScope.of(context);
    final threshold = int.parse(_thresholdController.text.trim());

    final result = _isEditing
        ? provider.updateVariety(
            plantId: widget.existingPlant!.id,
            name: _nameController.text,
            category: _category,
            location: _locationController.text,
            lowStockThreshold: threshold,
            status: _status,
          )
        : provider.addVariety(
            name: _nameController.text,
            category: _category,
            location: _locationController.text,
            quantity: int.parse(_quantityController.text.trim()),
            lowStockThreshold: threshold,
            status: _status,
          );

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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit plant variety' : 'Add plant variety',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Variety name',
                  hintText: 'e.g., Coconut Seedling',
                  prefixIcon: Icon(Icons.local_florist_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a variety name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final category in kPlantCategories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Section / Greenhouse',
                  hintText: 'e.g., Shade House 1',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (!_isEditing) ...[
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Opening qty',
                          prefixIcon: Icon(Icons.numbers),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Enter 0 or more';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: TextFormField(
                      controller: _thresholdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Low-stock alert',
                        prefixIcon: Icon(Icons.warning_amber_outlined),
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter 0 or more';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PlantStatus>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Condition status',
                  prefixIcon: Icon(Icons.health_and_safety_outlined),
                ),
                items: [
                  for (final status in PlantStatus.values)
                    DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_isEditing ? Icons.save_outlined : Icons.add),
                label: Text(_isEditing ? 'Save changes' : 'Add variety'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
