import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../data/models/account_model.dart';
import '../../data/models/transaction_model.dart';

class PdfExporter {
  static Future<File> exportAccountTransactions({
    required AccountModel account,
    required List<TransactionModel> transactions,
    required String filterLabel,
    required String dateRangeLabel,
    required double totalCheckIn,
    required double totalCheckOut,
    required double balance,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (_) {
          return [
            pw.Text(
              'Finance Tracker — ${account.name}',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Text('Filter: $filterLabel'),
            pw.Text('Date range: $dateRangeLabel'),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _metric('Total Check In', _pdfCurrency(totalCheckIn)),
                  _metric('Total Check Out', _pdfCurrency(totalCheckOut)),
                  _metric('Balance', _pdfCurrency(balance)),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              columnWidths: const {
                0: pw.FlexColumnWidth(2.2),
                1: pw.FlexColumnWidth(1.2),
                2: pw.FlexColumnWidth(1.3),
                3: pw.FlexColumnWidth(1.6),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _cell('Title', bold: true),
                    _cell('Type', bold: true),
                    _cell('Amount', bold: true),
                    _cell('Date', bold: true),
                  ],
                ),
                ...transactions.map((t) {
                  return pw.TableRow(
                    children: [
                      _cell(t.title),
                      _cell(t.type == TransactionType.checkIn ? 'Check In' : 'Check Out'),
                      _cell(_pdfCurrency(t.amount)),
                      _cell(_pdfDate(t.createdAt)),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final safeName = account.name.trim().isEmpty ? 'account' : account.name.trim().replaceAll(RegExp(r'\s+'), '_');
    final file = File('${dir.path}/transactions_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static Future<void> sharePdf(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: 'Transactions PDF');
  }

  static pw.Widget _metric(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  static pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: 10),
      ),
    );
  }

  static String _pdfCurrency(double amount) => 'INR ${amount.toStringAsFixed(2)}';
  static String _pdfDate(DateTime dateTime) => DateFormat('dd MMM, yyyy hh:mm a').format(dateTime);
}

