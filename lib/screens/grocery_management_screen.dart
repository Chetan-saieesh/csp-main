import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/grocery_item.dart';
import '../services/storage_service.dart';
// import '../services/firebase_service.dart'; // Temporarily disabled
import '../widgets/add_edit_grocery_dialog.dart';

class GroceryManagementScreen extends StatefulWidget {
  const GroceryManagementScreen({super.key});

  @override
  State<GroceryManagementScreen> createState() =>
      _GroceryManagementScreenState();
}

class _GroceryManagementScreenState extends State<GroceryManagementScreen> {
  List<GroceryItem> _groceryItems = [];

  @override
  void initState() {
    super.initState();
    _loadGroceryItems();
  }

  void _loadGroceryItems() {
    setState(() {
      _groceryItems = StorageService.getAllGroceryItems();
    });
  }

  Future<void> _addGroceryItem() async {
    final result = await showDialog<GroceryItem>(
      context: context,
      builder: (context) => const AddEditGroceryDialog(),
    );

    if (result != null) {
      await StorageService.addGroceryItem(result);
      // await FirebaseService.syncGroceryItemToFirebase(result); // Temporarily disabled
      _loadGroceryItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.name} added successfully')),
        );
      }
    }
  }

  Future<void> _editGroceryItem(GroceryItem item) async {
    final result = await showDialog<GroceryItem>(
      context: context,
      builder: (context) => AddEditGroceryDialog(item: item),
    );

    if (result != null) {
      await StorageService.updateGroceryItem(result);
      // await FirebaseService.syncGroceryItemToFirebase(result); // Temporarily disabled
      _loadGroceryItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.name} updated successfully')),
        );
      }
    }
  }

  Future<void> _deleteGroceryItem(GroceryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService.deleteGroceryItem(item.id);
      // await FirebaseService.deleteGroceryItemFromFirebase(item.id); // Temporarily disabled
      _loadGroceryItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.name} deleted successfully')),
        );
      }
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
                    'No grocery items yet',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first grocery item to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _groceryItems.length,
              itemBuilder: (context, index) {
                final item = _groceryItems[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Slidable(
                    key: ValueKey(item.id),
                    endActionPane: ActionPane(
                      motion: const ScrollMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _editGroceryItem(item),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          icon: Icons.edit,
                          label: 'Edit',
                        ),
                        SlidableAction(
                          onPressed: (_) => _deleteGroceryItem(item),
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          item.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text('Unit: ${item.unit}'),
                      trailing: Icon(
                        Icons.drag_handle,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGroceryItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}
