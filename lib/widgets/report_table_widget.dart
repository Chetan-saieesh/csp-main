import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report_data.dart';

class ReportTableWidget extends StatelessWidget {
  final ReportData reportData;

  const ReportTableWidget({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: WidgetStateProperty.all(Colors.grey[200]),
          columns: [
            const DataColumn(
              label: Text(
                'Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...reportData.groceryItems.map((item) => DataColumn(
                  label: Text(
                    '${item.name}\n(${item.unit})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                )),
            const DataColumn(
              label: Text(
                'Notes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: [
            ...reportData.dailyRows.map((row) => DataRow(
                  cells: [
                    DataCell(
                      Text(DateFormat('dd-MM-yyyy').format(row.date)),
                    ),
                    ...reportData.groceryItems.map((item) => DataCell(
                          Text(
                            row.getQuantityForItem(item.id).toStringAsFixed(1),
                            textAlign: TextAlign.center,
                          ),
                        )),
                    DataCell(
                      Text(
                        row.notes ?? '',
                        style: TextStyle(
                          fontStyle: row.notes == null
                              ? FontStyle.italic
                              : FontStyle.normal,
                          color: row.notes == null ? Colors.grey : null,
                        ),
                      ),
                    ),
                  ],
                )),
            // Totals row
            DataRow(
              color: WidgetStateProperty.all(Colors.blue[50]),
              cells: [
                const DataCell(
                  Text(
                    'TOTALS',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...reportData.groceryItems.map((item) => DataCell(
                      Text(
                        (reportData.totalQuantities[item.id] ?? 0.0)
                            .toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    )),
                const DataCell(Text('')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
