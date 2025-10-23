import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/report_data.dart';
import 'report_service.dart';
import 'school_settings_service.dart';

class PDFService {
  static Future<void> generateAndSaveReport({
    required ReportData reportData,
    required String fileName,
  }) async {
    try {
      final pdf = await _generatePDF(reportData);
      final pdfBytes = await pdf.save();

      // For web, use the printing package's share functionality
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '$fileName.pdf',
      );
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  static Future<pw.Document> _generatePDF(ReportData reportData) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            _buildHeader(reportData),
            pw.SizedBox(height: 30),
            _buildSummaryTable(reportData),
            pw.SizedBox(height: 30),
            _buildTotalsTable(reportData),
            pw.SizedBox(height: 30),
            _buildDetailedTable(reportData),
            pw.SizedBox(height: 30),
            _buildSummarySection(reportData),
          ];
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildHeader(ReportData reportData) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final schoolInfo = SchoolSettingsService.getSchoolInfo();

    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        border: pw.Border.all(color: PdfColors.blue200),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // School Information
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    schoolInfo['name'] ?? 'Your School Name',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  if (schoolInfo['address']?.isNotEmpty == true)
                    pw.Text(
                      schoolInfo['address']!,
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                  if (schoolInfo['phone']?.isNotEmpty == true)
                    pw.Text(
                      'Phone: ${schoolInfo['phone']}',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'GROCERY USAGE REPORT',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue600,
                    ),
                  ),
                  pw.Text(
                    'Generated: ${dateFormat.format(DateTime.now())}',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Text(
            'Daily Grocery Usage Report',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Period: ${dateFormat.format(reportData.startDate)} to ${dateFormat.format(reportData.endDate)}',
            style: const pw.TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryTable(ReportData reportData) {
    final stats = ReportService.getSummaryStats(
      startDate: reportData.startDate,
      endDate: reportData.endDate,
    );

    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Summary',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Value',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),
        _buildTableRow('Total Days', '${stats['totalDays']}'),
        _buildTableRow('Total Items', '${stats['totalItems']}'),
        _buildTableRow('Total Entries', '${stats['entriesCount']}'),
        _buildTableRow(
            'Average per Day', '${stats['averagePerDay'].toStringAsFixed(2)}'),
      ],
    );
  }

  static pw.Widget _buildDetailedTable(ReportData reportData) {
    final dateFormat = DateFormat('dd-MM-yyyy');

    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: const pw.FixedColumnWidth(80),
        ...{ for (var item in reportData.groceryItems) reportData.groceryItems.indexOf(item) + 1 : const pw.FlexColumnWidth(2) },
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text('Date',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            ...reportData.groceryItems.map((item) => pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    '${item.name}\n(${item.unit})',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 10),
                    textAlign: pw.TextAlign.center,
                  ),
                )),
          ],
        ),
        // Data rows
        ...reportData.dailyRows.map((row) => pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(dateFormat.format(row.date),
                      style: const pw.TextStyle(fontSize: 10)),
                ),
                ...reportData.groceryItems.map((item) => pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        row.getQuantityForItem(item.id).toStringAsFixed(1),
                        style: const pw.TextStyle(fontSize: 10),
                        textAlign: pw.TextAlign.center,
                      ),
                    )),
              ],
            )),
      ],
    );
  }

  static pw.Widget _buildTotalsTable(ReportData reportData) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: const pw.FixedColumnWidth(100),
        1: const pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Item',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Total',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),
        ...reportData.groceryItems.map((item) => _buildTableRow(
              item.name,
              '${reportData.totalQuantities[item.id]?.toStringAsFixed(1) ?? '0.0'} ${item.unit}',
            )),
      ],
    );
  }

  static pw.TableRow _buildTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(value),
        ),
      ],
    );
  }

  static pw.Widget _buildSummarySection(ReportData reportData) {
    final stats = ReportService.getSummaryStats(
      startDate: reportData.startDate,
      endDate: reportData.endDate,
    );

    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Report Summary',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 15),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Total Days: ${stats['totalDays']}',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Text('Total Items: ${stats['totalItems']}',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Text('Total Entries: ${stats['entriesCount']}',
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                      'Average per Day: ${stats['averagePerDay'].toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Text(
                      'Total Quantity: ${stats['totalQuantity'].toStringAsFixed(1)}',
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Text(
            'Remarks: This report shows the daily grocery consumption for the specified period. All quantities are recorded in their respective units as defined in the inventory.',
            style: pw.TextStyle(
              fontSize: 11,
              color: PdfColors.grey600,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> printPDF({
    required ReportData reportData,
    required String fileName,
  }) async {
    try {
      final pdf = await _generatePDF(reportData);
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: fileName,
      );
    } catch (e) {
      throw Exception('Failed to print PDF: $e');
    }
  }
}
