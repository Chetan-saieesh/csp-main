import '../models/report_data.dart';
import 'storage_service.dart';

class ReportService {
  static ReportData generateReport({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final groceryItems = StorageService.getAllGroceryItems();
    final dailyEntries = StorageService.getDailyEntriesInRange(startDate, endDate);
    
    // Calculate total quantities for each grocery item
    final totalQuantities = <String, double>{};
    
    for (var item in groceryItems) {
      double total = 0.0;
      for (var entry in dailyEntries) {
        total += entry.getQuantityForItem(item.id);
      }
      totalQuantities[item.id] = total;
    }

    return ReportData(
      startDate: startDate,
      endDate: endDate,
      groceryItems: groceryItems,
      dailyEntries: dailyEntries,
      totalQuantities: totalQuantities,
    );
  }

  static Map<String, double> getMonthlyTotals(DateTime month) {
    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);
    
    final report = generateReport(startDate: startDate, endDate: endDate);
    return report.totals;
  }

  static List<Map<String, dynamic>> getChartData({
    required DateTime startDate,
    required DateTime endDate,
    required String chartType, // 'bar', 'pie', 'line'
  }) {
    final report = generateReport(startDate: startDate, endDate: endDate);
    
    switch (chartType) {
      case 'bar':
        return _getBarChartData(report);
      case 'pie':
        return _getPieChartData(report);
      case 'line':
        return _getLineChartData(report);
      default:
        return _getBarChartData(report);
    }
  }

  static List<Map<String, dynamic>> _getBarChartData(ReportData report) {
    return report.groceryItems.map((item) {
      return {
        'name': item.name,
        'value': report.totalQuantities[item.id] ?? 0.0,
        'unit': item.unit,
        'color': _getColorForItem(item.name),
      };
    }).toList();
  }

  static List<Map<String, dynamic>> _getPieChartData(ReportData report) {
    final total = report.totalQuantities.values.fold(0.0, (sum, value) => sum + value);
    
    return report.groceryItems.map((item) {
      final value = report.totalQuantities[item.id] ?? 0.0;
      final percentage = total > 0 ? (value / total) * 100 : 0.0;
      
      return {
        'name': item.name,
        'value': value,
        'percentage': percentage,
        'unit': item.unit,
        'color': _getColorForItem(item.name),
      };
    }).toList();
  }

  static List<Map<String, dynamic>> _getLineChartData(ReportData report) {
    final List<Map<String, dynamic>> data = [];
    
    for (var row in report.dailyRows) {
      final dayData = {
        'date': row.date,
        'day': '${row.date.day}/${row.date.month}',
      };
      
      for (var item in report.groceryItems) {
        dayData[item.name] = row.getQuantityForItem(item.id);
      }
      
      data.add(dayData);
    }
    
    return data;
  }

  static String _getColorForItem(String itemName) {
    // Simple color assignment based on item name hash
    final colors = [
      '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
      '#DDA0DD', '#98D8C8', '#F7DC6F', '#BB8FCE', '#85C1E9',
      '#F8C471', '#82E0AA', '#F1948A', '#85C1E9', '#D7BDE2'
    ];
    
    final hash = itemName.hashCode.abs();
    return colors[hash % colors.length];
  }

  static Map<String, dynamic> getSummaryStats({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final report = generateReport(startDate: startDate, endDate: endDate);
    final totalDays = endDate.difference(startDate).inDays + 1;
    final totalItems = report.groceryItems.length;
    final totalQuantity = report.totalQuantities.values.fold(0.0, (sum, value) => sum + value);
    
    return {
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      'totalItems': totalItems,
      'totalQuantity': totalQuantity,
      'averagePerDay': totalDays > 0 ? totalQuantity / totalDays : 0.0,
      'entriesCount': report.dailyEntries.length,
    };
  }
}
