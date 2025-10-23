import 'package:flutter/material.dart';
import '../models/grocery_item.dart';

class AddEditGroceryDialog extends StatefulWidget {
  final GroceryItem? item;

  const AddEditGroceryDialog({super.key, this.item});

  @override
  State<AddEditGroceryDialog> createState() => _AddEditGroceryDialogState();
}

class _AddEditGroceryDialogState extends State<AddEditGroceryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _unitController = TextEditingController();
  
  final List<String> _commonUnits = [
    'kg', 'grams', 'pcs', 'pieces', 'liters', 'ml', 'packets', 'boxes', 'bottles'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameController.text = widget.item!.name;
      _unitController.text = widget.item!.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final item = widget.item != null
          ? widget.item!.copyWith(
              name: _nameController.text.trim(),
              unit: _unitController.text.trim(),
              updatedAt: DateTime.now(),
            )
          : GroceryItem.create(
              name: _nameController.text.trim(),
              unit: _unitController.text.trim(),
            );
      
      Navigator.of(context).pop(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item != null ? 'Edit Grocery Item' : 'Add Grocery Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                hintText: 'e.g., Rice, Dal, Vegetables',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _unitController,
              decoration: InputDecoration(
                labelText: 'Unit',
                hintText: 'e.g., kg, pcs, liters',
                border: const OutlineInputBorder(),
                suffixIcon: PopupMenuButton<String>(
                  icon: const Icon(Icons.arrow_drop_down),
                  onSelected: (unit) {
                    _unitController.text = unit;
                  },
                  itemBuilder: (context) => _commonUnits.map((unit) => 
                    PopupMenuItem(
                      value: unit,
                      child: Text(unit),
                    ),
                  ).toList(),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter unit';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.item != null ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}
