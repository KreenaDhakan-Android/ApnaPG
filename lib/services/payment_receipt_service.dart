
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PaymentReceiptService {
  PaymentReceiptService._();

  static Future<Uint8List> generateReceipt({
    required String receiptNumber,
    required String pgName,
    required String residentName,
    required String residentId,
    required String paymentType,
    required String amount,
    required String paymentMethod,
    required String paymentDate,
    required String paymentMonth,
    String transactionReference = '',
    String receivedBy = 'Owner',
  }) async {
    final pdf = pw.Document();

    final blue = PdfColor.fromHex('#06498E');
    final lightBlue = PdfColor.fromHex('#EAF3FF');
    final grey = PdfColor.fromHex('#64748B');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(22),
                decoration: pw.BoxDecoration(
                  color: blue,
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'APNAPG',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 25,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'PAYMENT RECEIPT',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 25),

              pw.Text(
                'Receipt Details',
                style: pw.TextStyle(
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                  color: blue,
                ),
              ),

              pw.SizedBox(height: 12),

              _detailRow('Receipt Number', receiptNumber),
              _detailRow('PG Name', pgName),
              _detailRow('Resident Name', residentName),
              _detailRow('Resident ID', residentId),
              _detailRow('Payment Date', paymentDate),
              _detailRow('Billing Month', paymentMonth),

              pw.SizedBox(height: 20),

              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(18),
                decoration: pw.BoxDecoration(
                  color: lightBlue,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'PAYMENT AMOUNT',
                      style: pw.TextStyle(
                        fontSize: 11,
                        color: grey,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Rs. $amount',
                      style: pw.TextStyle(
                        fontSize: 26,
                        color: blue,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                'Payment Information',
                style: pw.TextStyle(
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                  color: blue,
                ),
              ),

              pw.SizedBox(height: 12),

              _detailRow('Payment Type', paymentType),
              _detailRow('Payment Method', paymentMethod),
              _detailRow(
                'Transaction Reference',
                transactionReference.isEmpty
                    ? 'Not provided'
                    : transactionReference,
              ),
              _detailRow('Received By', receivedBy),
              _detailRow('Payment Status', 'Confirmed'),

              pw.Spacer(),

              pw.Divider(color: PdfColors.grey300),

              pw.SizedBox(height: 10),

              pw.Center(
                child: pw.Text(
                  'Thank you for your payment!',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: blue,
                  ),
                ),
              ),

              pw.SizedBox(height: 5),

              pw.Center(
                child: pw.Text(
                  'This is a computer-generated payment receipt.',
                  style: pw.TextStyle(
                    fontSize: 9,
                    color: grey,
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

  static pw.Widget _detailRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 7),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 155,
            child: pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 11,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value.isEmpty ? '-' : value,
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> shareReceipt({
    required String receiptNumber,
    required String pgName,
    required String residentName,
    required String residentId,
    required String paymentType,
    required String amount,
    required String paymentMethod,
    required String paymentDate,
    required String paymentMonth,
    String transactionReference = '',
    String receivedBy = 'Owner',
  }) async {
    final pdfBytes = await generateReceipt(
      receiptNumber: receiptNumber,
      pgName: pgName,
      residentName: residentName,
      residentId: residentId,
      paymentType: paymentType,
      amount: amount,
      paymentMethod: paymentMethod,
      paymentDate: paymentDate,
      paymentMonth: paymentMonth,
      transactionReference: transactionReference,
      receivedBy: receivedBy,
    );

    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'ApnaPG_Receipt_$receiptNumber.pdf',
    );
  }
}
