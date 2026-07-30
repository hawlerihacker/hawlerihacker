import 'dart:io';

import 'package:buckler_inspector/models/report.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfService {
  PdfService._();

  static final PdfService instance = PdfService._();

  Future<void> exportReport(Report report) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(report.title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Paragraph(text: 'Date: ${report.date.toLocal()}'.split('.').first),
          pw.SizedBox(height: 12),
          pw.Paragraph(text: report.summary),
          pw.Divider(),
          pw.Paragraph(text: report.details),
          if (report.photoPaths.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Photos', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: report.photoPaths.map((path) => pw.Text(path)).toList(),
            ),
          ],
        ],
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/report_${report.id}.pdf');
    await file.writeAsBytes(await pdf.save());
  }
}
