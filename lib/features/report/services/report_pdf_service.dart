import 'dart:ui' as ui;
import 'package:flutter/material.dart' as flutter;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../models/report_model.dart';

class ReportPdfService {
  static Future<Uint8List> _textToImage(String text) async {
    final textPainter = flutter.TextPainter(
      text: flutter.TextSpan(
        text: text,
        style: const flutter.TextStyle(
          fontSize: 14,
          color: flutter.Colors.black87,
          height: 1.5,
        ),
      ),
      textDirection: flutter.TextDirection.ltr,
    );
    
    textPainter.layout(maxWidth: 450);

    final recorder = ui.PictureRecorder();
    final canvas = flutter.Canvas(recorder);
    
    canvas.drawRect(
      flutter.Rect.fromLTWH(0, 0, textPainter.width.clamp(1.0, 500.0), textPainter.height.clamp(1.0, 3000.0)),
      flutter.Paint()..color = flutter.Colors.white,
    );
    
    textPainter.paint(canvas, flutter.Offset.zero);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      textPainter.width.ceil().clamp(1, 1000),
      textPainter.height.ceil().clamp(1, 3000),
    );

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      return Uint8List(0); // Safe fallback instead of crashing with a null error
    }
    return byteData.buffer.asUint8List();
  }

  static Future<Uint8List> generateReportPdf({
    required String programName,
    required ReportModel report,
  }) async {
    final pdf = pw.Document();

    final cleanText = report.description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ');

    final reportImageBytes = await _textToImage(cleanText);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '$programName Report',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(thickness: 1, color: PdfColors.grey400),
              pw.SizedBox(height: 16),
              pw.Expanded(
                child: reportImageBytes.isEmpty
                    ? pw.Text('No content to display')
                    : pw.Center(
                        child: pw.Image(
                          pw.MemoryImage(reportImageBytes),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}