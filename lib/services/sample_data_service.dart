import '../models/grocery_item.dart';
import '../models/daily_entry.dart';
import 'storage_service.dart';
// import 'firebase_service.dart'; // Temporarily disabled

class SampleDataService {
  static final List<Map<String, String>> _sampleGroceryItems = [
    {'name': 'Rice', 'unit': 'kg'},
    {'name': 'Dal', 'unit': 'kg'},
    {'name': 'Vegetables', 'unit': 'kg'},
    {'name': 'Chikkis', 'unit': 'pcs'},
    {'name': 'Oil', 'unit': 'liters'},
    {'name': 'Salt', 'unit': 'kg'},
    {'name': 'Sugar', 'unit': 'kg'},
    {'name': 'Tea Leaves', 'unit': 'kg'},
    {'name': 'Milk', 'unit': 'liters'},
    {'name': 'Bread', 'unit': 'pcs'},
    {'name': 'Eggs', 'unit': 'pcs'},
    {'name': 'Onions', 'unit': 'kg'},
    {'name': 'Tomatoes', 'unit': 'kg'},
    {'name': 'Potatoes', 'unit': 'kg'},
    {'name': 'Spices', 'unit': 'kg'},
  ];

  static Future<void> addSampleGroceryItems() async {
    final existingItems = StorageService.getAllGroceryItems();
    
    // Only add sample items if no items exist
    if (existingItems.isEmpty) {
      for (var itemData in _sampleGroceryItems) {
        final item = GroceryItem.create(
          name: itemData['name']!,
          unit: itemData['unit']!,
        );
        
        await StorageService.addGroceryItem(item);
        // await FirebaseService.syncGroceryItemToFirebase(item); // Temporarily disabled
      }
    }
  }

  static Future<void> addSampleDailyEntries() async {
    final existingEntries = StorageService.getAllDailyEntries();
    
    // Only add sample entries if no entries exist
    if (existingEntries.isEmpty) {
      final groceryItems = StorageService.getAllGroceryItems();
      
      if (groceryItems.isNotEmpty) {
        // Add sample entries for the last 7 days
        for (int i = 6; i >= 0; i--) {
          final date = DateTime.now().subtract(Duration(days: i));
          final quantities = <String, double>{};
          
          // Add random sample quantities
          for (var item in groceryItems) {
            switch (item.name.toLowerCase()) {
              case 'rice':
                quantities[item.id] = 2.0 + (i * 0.5);
                break;
              case 'dal':
                quantities[item.id] = 1.0 + (i * 0.2);
                break;
              case 'vegetables':
                quantities[item.id] = 3.0 + (i * 0.3);
                break;
              case 'chikkis':
                quantities[item.id] = 20.0 + (i * 5.0);
                break;
              case 'oil':
                quantities[item.id] = 0.5 + (i * 0.1);
                break;
              case 'milk':
                quantities[item.id] = 2.0 + (i * 0.2);
                break;
              case 'bread':
                quantities[item.id] = 4.0 + (i * 1.0);
                break;
              case 'eggs':
                quantities[item.id] = 12.0 + (i * 2.0);
                break;
              default:
                quantities[item.id] = 1.0 + (i * 0.1);
            }
          }
          
          final entry = DailyEntry.create(
            date: date,
            quantities: quantities,
            notes: i == 0 ? 'Regular daily consumption' : null,
          );
          
          await StorageService.addDailyEntry(entry);
          // await FirebaseService.syncDailyEntryToFirebase(entry); // Temporarily disabled
        }
      }
    }
  }

  static Future<void> clearAllData() async {
    await StorageService.clearAllData();
  }

  static bool hasData() {
    return StorageService.getGroceryItemsCount() > 0 || 
           StorageService.getDailyEntriesCount() > 0;
  }
}
