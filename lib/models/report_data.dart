import 'grocery_item.dart';
import 'daily_entry.dart';

class ReportData {
  final DateTime startDate;
  final DateTime endDate;
  final List<GroceryItem> groceryItems;
  final List<DailyEntry> dailyEntries;
  final Map<String, double> totalQuantities;

  ReportData({
    required this.startDate,
    required this.endDate,
    required this.groceryItems,
    required this.dailyEntries,
    required this.totalQuantities,
  });

  List<DailyReportRow> get dailyRows {
    final Map<DateTime, DailyEntry> entryMap = {
      for (var entry in dailyEntries) entry.date: entry
    };

    final List<DailyReportRow> rows = [];
    var currentDate = DateTime(startDate.year, startDate.month, startDate.day);
    final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);

    while (!currentDate.isAfter(endDateOnly)) {
      final entry = entryMap[currentDate];
      final quantities = <String, double>{};
      
      for (var item in groceryItems) {
        quantities[item.id] = entry?.getQuantityForItem(item.id) ?? 0.0;
      }

      rows.add(DailyReportRow(
        date: currentDate,
        quantities: quantities,
        notes: entry?.notes,
      ));

      currentDate = currentDate.add(const Duration(days: 1));
    }

    return rows;
  }

  Map<String, double> get totals {
    final totals = <String, double>{};
    for (var item in groceryItems) {
      totals[item.id] = totalQuantities[item.id] ?? 0.0;
    }
    return totals;
  }
}

class DailyReportRow {
  final DateTime date;
  final Map<String, double> quantities;
  final String? notes;

  DailyReportRow({
    required this.date,
    required this.quantities,
    this.notes,
  });

  double getQuantityForItem(String itemId) {
    return quantities[itemId] ?? 0.0;
  }
}
