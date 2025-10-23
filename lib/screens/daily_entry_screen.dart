import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/grocery_item.dart';
import '../models/daily_entry.dart';
import '../services/storage_service.dart';
// import '../services/firebase_service.dart'; // Temporarily disabled

class DailyEntryScreen extends StatefulWidget {
  const DailyEntryScreen({super.key});

  @override
  State<DailyEntryScreen> createState() => _DailyEntryScreenState();
}

class _DailyEntryScreenState extends State<DailyEntryScreen> {
  DateTime _selectedDate = DateTime.now();
  List<GroceryItem> _groceryItems = [];
  final Map<String, TextEditingController> _controllers = {};
  final TextEditingController _notesController = TextEditingController();
  DailyEntry? _currentEntry;

  @override
  void initState() {
    super.initState();
    _loadGroceryItems();
    _loadEntryForDate(_selectedDate);
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  void _loadGroceryItems() {
    setState(() {
      _groceryItems = StorageService.getAllGroceryItems();
      _initializeControllers();
    });
  }

  void _initializeControllers() {
    // Dispose existing controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();

    // Create new controllers
    for (var item in _groceryItems) {
      _controllers[item.id] = TextEditingController();
    }
  }

  Future<void> _loadEntryForDate(DateTime date) async {
    final entry = StorageService.getDailyEntryForDate(date);
    setState(() {
      _currentEntry = entry;
      _selectedDate = date;
    });

    // Load existing data into controllers
    for (var item in _groceryItems) {
      final quantity = entry?.getQuantityForItem(item.id) ?? 0.0;
      _controllers[item.id]?.text = quantity > 0 ? quantity.toString() : '';
    }
    _notesController.text = entry?.notes ?? '';
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && date != _selectedDate) {
      await _loadEntryForDate(date);
    }
  }

  Future<void> _saveEntry() async {
    final quantities = <String, double>{};

    for (var item in _groceryItems) {
      final controller = _controllers[item.id];
      if (controller != null && controller.text.isNotEmpty) {
        final quantity = double.tryParse(controller.text) ?? 0.0;
        if (quantity > 0) {
          quantities[item.id] = quantity;
        }
      }
    }

    final entry = DailyEntry.create(
      date: _selectedDate,
      quantities: quantities,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (_currentEntry != null) {
      entry.id = _currentEntry!.id;
      entry.createdAt = _currentEntry!.createdAt;
    }

    await StorageService.addDailyEntry(entry);
    // await FirebaseService.syncDailyEntryToFirebase(entry); // Temporarily disabled

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry saved successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _groceryItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No grocery items found',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add grocery items first to start tracking',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Date selector
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Select Date'),
                      subtitle:
                          Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: _selectDate,
                    ),
                  ),
                ),

                // Entry form
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Grocery items
                      ..._groceryItems.map((item) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _controllers[item.id],
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Quantity (${item.unit})',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _controllers[item.id]?.clear();
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),

                      // Notes
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Notes (Optional)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _notesController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  hintText: 'Add any additional notes...',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: _groceryItems.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _saveEntry,
              icon: const Icon(Icons.save),
              label: const Text('Save Entry'),
            )
          : null,
    );
  }
}
