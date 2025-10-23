import 'package:hive_flutter/hive_flutter.dart';
import '../models/grocery_item.dart';
import '../models/daily_entry.dart';

class StorageService {
  static const String _groceryBoxName = 'grocery_items';
  static const String _dailyEntryBoxName = 'daily_entries';

  static late Box<GroceryItem> _groceryBox;
  static late Box<DailyEntry> _dailyEntryBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(GroceryItemAdapter());
    Hive.registerAdapter(DailyEntryAdapter());
    
    // Open boxes
    _groceryBox = await Hive.openBox<GroceryItem>(_groceryBoxName);
    _dailyEntryBox = await Hive.openBox<DailyEntry>(_dailyEntryBoxName);
  }

  // Grocery Items CRUD
  static Future<void> addGroceryItem(GroceryItem item) async {
    await _groceryBox.put(item.id, item);
  }

  static Future<void> updateGroceryItem(GroceryItem item) async {
    await _groceryBox.put(item.id, item);
  }

  static Future<void> deleteGroceryItem(String id) async {
    await _groceryBox.delete(id);
  }

  static List<GroceryItem> getAllGroceryItems() {
    return _groceryBox.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  static GroceryItem? getGroceryItem(String id) {
    return _groceryBox.get(id);
  }

  // Daily Entries CRUD
  static Future<void> addDailyEntry(DailyEntry entry) async {
    await _dailyEntryBox.put(entry.id, entry);
  }

  static Future<void> updateDailyEntry(DailyEntry entry) async {
    await _dailyEntryBox.put(entry.id, entry);
  }

  static Future<void> deleteDailyEntry(String id) async {
    await _dailyEntryBox.delete(id);
  }

  static List<DailyEntry> getAllDailyEntries() {
    return _dailyEntryBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static DailyEntry? getDailyEntryForDate(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    return _dailyEntryBox.values.firstWhere(
      (entry) => 
        entry.date.year == dateOnly.year &&
        entry.date.month == dateOnly.month &&
        entry.date.day == dateOnly.day,
      orElse: () => DailyEntry.create(date: dateOnly),
    );
  }

  static List<DailyEntry> getDailyEntriesInRange(DateTime startDate, DateTime endDate) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    
    return _dailyEntryBox.values.where((entry) {
      final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
      return !entryDate.isBefore(start) && !entryDate.isAfter(end);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  // Utility methods
  static Future<void> clearAllData() async {
    await _groceryBox.clear();
    await _dailyEntryBox.clear();
  }

  static int getGroceryItemsCount() {
    return _groceryBox.length;
  }

  static int getDailyEntriesCount() {
    return _dailyEntryBox.length;
  }

  static Future<void> close() async {
    await _groceryBox.close();
    await _dailyEntryBox.close();
  }
}
