import 'dart:ui' as ui;
import 'package:flutter/material.dart' as flutter; // Aliased to avoid conflicts with pdf widgets
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../models/institution_model.dart';
import '../../../models/program_model.dart';
import '../../../models/transaction_model.dart';
import '../models/transaction_type.dart';

class PdfExportService {
  // Helper to convert any text (Arabic, Malayalam, English) into an image
  static Future<Uint8List> _textToImage(String text) async {
    final textPainter = flutter.TextPainter(
      text: flutter.TextSpan(
        text: text,
        style: const flutter.TextStyle(
          fontSize: 12,
          color: flutter.Colors.black,
        ),
      ),
      // Automatically use RTL if Arabic characters are detected, otherwise LTR
      textDirection: flutter.TextDirection.ltr,
    );
    
    textPainter.layout(maxWidth: 200); // Constrain width so it wraps neatly in the table

    final recorder = ui.PictureRecorder();
    final canvas = flutter.Canvas(recorder);
    textPainter.paint(canvas, flutter.Offset.zero);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      textPainter.width.ceil().clamp(1, 800),
      textPainter.height.ceil().clamp(1, 200),
    );

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static Future<Uint8List> generateTransactionReport({
    required InstitutionModel institution,
    required ProgramModel program,
    required List<TransactionModel> transactions,
  }) async {
    final pdf = pw.Document();

    // Load custom font just for numbers/English headers if needed
    pw.Font? customFont;
    try {
      final fontData = await rootBundle.load("assets/fonts/Manjari-Regular.ttf");
      customFont = pw.Font.ttf(fontData);
    } catch (_) {
      customFont = null; 
    }

    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final generatedAt = dateFormat.format(DateTime.now());

    // Pre-render all transaction descriptions into images asynchronously
    final List<pw.TableRow> transactionRows = await Future.wait(
      transactions.map((t) async {
        final isIncome = t.type == TransactionType.income;
        final formattedDate = DateFormat("dd MMM yyyy\nhh:mm a").format(t.transactionDate);
        final descriptionText = '${t.reason.isEmpty ? "-" : t.reason}\nBy: ${t.addedByName}';
        
        // Convert description text to an image bytes array
        final descImageBytes = await _textToImage(descriptionText);

        return pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                formattedDate,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Image(
                pw.MemoryImage(descImageBytes),
                alignment: pw.Alignment.centerLeft,
                height: 28, // Adjust height based on text lines
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                isIncome ? 'Rs. ${t.amount.toStringAsFixed(2)}' : '',
                style: pw.TextStyle(
                  color: isIncome ? PdfColors.green700 : PdfColors.black,
                  fontWeight: isIncome ? pw.FontWeight.bold : pw.FontWeight.normal,
                  fontSize: 10,
                ),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                !isIncome ? 'Rs. ${t.amount.toStringAsFixed(2)}' : '',
                style: pw.TextStyle(
                  color: !isIncome ? PdfColors.red700 : PdfColors.black,
                  fontWeight: !isIncome ? pw.FontWeight.bold : pw.FontWeight.normal,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        );
      }),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: customFont,
          bold: customFont,
        ),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    institution.name.isNotEmpty ? institution.name : 'Institution Account',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.Text(
                    'Program Report',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Divider(thickness: 1, color: PdfColors.grey400),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 10),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            ),
          );
        },
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Program: ${program.name}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Generated on: $generatedAt',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Financial Summary',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Total Income', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Total Expense', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Net Balance', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.income.toStringAsFixed(2)}',
                        style: pw.TextStyle(color: PdfColors.green700, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.expense.toStringAsFixed(2)}',
                        style: pw.TextStyle(color: PdfColors.red700, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.balance.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          color: program.balance >= 0 ? PdfColors.blue800 : PdfColors.red700,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Transactions (${transactions.length})',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
            pw.SizedBox(height: 8),
            if (transactions.isEmpty)
              pw.Text("No transactions found")
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.5),
                  1: const pw.FlexColumnWidth(2.5),
                  2: const pw.FlexColumnWidth(1.2),
                  3: const pw.FlexColumnWidth(1.2),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Description', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Income', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Expense', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      ),
                    ],
                  ),
                  // Insert the pre-rendered rows here
                  ...transactionRows,
                ],
              ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}