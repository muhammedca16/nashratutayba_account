import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../models/institution_model.dart';
import '../../../models/program_model.dart';
import '../../../models/transaction_model.dart';
import '../models/transaction_type.dart';

class PdfExportService {
  static Future<Uint8List> generateTransactionReport({
    required InstitutionModel institution,
    required ProgramModel program,
    required List<TransactionModel> transactions,
  }) async {
    final pdf = pw.Document();

    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final generatedAt = dateFormat.format(DateTime.now());

    final incomeTransactions = transactions
    .where((t) => t.type == TransactionType.income)
    .toList();

final expenseTransactions = transactions
    .where((t) => t.type == TransactionType.expense)
    .toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    institution.name.isNotEmpty
                        ? institution.name
                        : 'Institution Account',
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
                      child: pw.Text(
                        'Total Income',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Total Expense',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Net Balance',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.income.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          color: PdfColors.green700,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.expense.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          color: PdfColors.red700,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Rs. ${program.balance.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          color: program.balance >= 0
                              ? PdfColors.blue800
                              : PdfColors.red700,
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
  'Income Transactions (${incomeTransactions.length})',
  style: pw.TextStyle(
    fontSize: 15,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.green700,
  ),
),

pw.SizedBox(height: 8),

if (incomeTransactions.isEmpty)
  pw.Text("No income transactions")
else
  ...incomeTransactions.map(
    (t) => _transactionCard(
      t,
      PdfColors.green700,
    ),
  ),

pw.SizedBox(height: 20),

pw.Text(
  'Expense Transactions (${expenseTransactions.length})',
  style: pw.TextStyle(
    fontSize: 15,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.red700,
  ),
),

pw.SizedBox(height: 8),

if (expenseTransactions.isEmpty)
  pw.Text("No expense transactions")
else
  ...expenseTransactions.map(
    (t) => _transactionCard(
      t,
      PdfColors.red700,
    ),
  ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}

pw.Widget _transactionCard(
  TransactionModel t,
  PdfColor color,
) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 10),
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(
        color: PdfColors.grey300,
      ),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment:
              pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              DateFormat(
                "dd MMM yyyy",
              ).format(t.transactionDate),
            ),
            pw.Text(
              "₹${t.amount.toStringAsFixed(2)}",
              style: pw.TextStyle(
                color: color,
                fontWeight: pw.FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),

        pw.SizedBox(height: 5),

        pw.Text(
          t.reason.isEmpty
              ? "-"
              : t.reason,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(height: 3),

        pw.Text(
          "Added By : ${t.addedByName}",
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),

        pw.Text(
          DateFormat(
            "hh:mm a",
          ).format(t.transactionDate),
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
      ],
    ),
  );
}