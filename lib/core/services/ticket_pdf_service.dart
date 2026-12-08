import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/app_models.dart';

class TicketPdfService {
  static String _asciiSafe(String input) {
    return input
        .replaceAll('ğ', 'g')
        .replaceAll('Ğ', 'G')
        .replaceAll('ü', 'u')
        .replaceAll('Ü', 'U')
        .replaceAll('ş', 's')
        .replaceAll('Ş', 'S')
        .replaceAll('ı', 'i')
        .replaceAll('İ', 'I')
        .replaceAll('ö', 'o')
        .replaceAll('Ö', 'O')
        .replaceAll('ç', 'c')
        .replaceAll('Ç', 'C')
        .replaceAll('₺', 'TL ')
        .replaceAll('•', '-');
  }

  Future<void> downloadTicketPdf(TicketModel ticket, {required String holderName}) async {
    final doc = pw.Document();
    final primaryColor = PdfColor.fromInt(0xFF4E46E5);
    final darkColor = PdfColor.fromInt(0xFF13152E);
    final mutedColor = PdfColor.fromInt(0xFF6B7280);
    final borderColor = PdfColor.fromInt(0xFFE5E7EB);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Üst Başlık
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(24),
                decoration: pw.BoxDecoration(
                  color: darkColor,
                  borderRadius: const pw.BorderRadius.vertical(top: pw.Radius.circular(16)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'BILETIXX DIJITAL BILET',
                          style: pw.TextStyle(
                            color: PdfColors.amber300,
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.4,
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: primaryColor,
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Text(
                            _asciiSafe(ticket.category),
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      _asciiSafe(ticket.title),
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Bilet Sahibi: ${_asciiSafe(holderName)}',
                      style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Detaylar + QR Kod
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(24),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  border: pw.Border.all(color: borderColor),
                  borderRadius: const pw.BorderRadius.vertical(bottom: pw.Radius.circular(16)),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _pdfInfo('TARIH & SAAT', _asciiSafe(ticket.dateTime), mutedColor, darkColor),
                        _pdfInfo('MEKAN', _asciiSafe(ticket.venue), mutedColor, darkColor),
                      ],
                    ),
                    pw.SizedBox(height: 16),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _pdfInfo('KOLTUK', _asciiSafe(ticket.seatInfo), mutedColor, darkColor),
                        _pdfInfo('GIRIS KAPISI', _asciiSafe(ticket.gate), mutedColor, darkColor),
                      ],
                    ),
                    pw.SizedBox(height: 16),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _pdfInfo('BILET KODU', _asciiSafe(ticket.ticketCode), mutedColor, primaryColor),
                        _pdfInfo('TUTAR', '${ticket.price} TL', mutedColor, darkColor),
                      ],
                    ),
                    pw.SizedBox(height: 24),
                    pw.Divider(color: borderColor),
                    pw.SizedBox(height: 24),
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: _asciiSafe(ticket.qrPayload),
                      width: 170,
                      height: 170,
                      color: darkColor,
                    ),
                    pw.SizedBox(height: 12),
                    pw.Text(
                      'Giris noktasinda bu QR kodu gorevliye okutunuz.',
                      style: pw.TextStyle(color: mutedColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    final bytes = await doc.save();
    final safeCode = ticket.ticketCode.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'BILETIXX_$safeCode.pdf',
    );
  }

  pw.Widget _pdfInfo(String label, String value, PdfColor labelColor, PdfColor valueColor) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(color: labelColor, fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: pw.TextStyle(color: valueColor, fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

final TicketPdfService ticketPdfService = TicketPdfService();
