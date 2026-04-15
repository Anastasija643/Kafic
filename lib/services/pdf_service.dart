import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/order_item.dart';

class PdfService {
  // Generiši PDF račun i vrati ga kao fajl
  static Future<File> generateReceiptPdf({
    required int tableNumber,
    required List<OrderItem> items,
    required double total,
    required DateTime date,
    String? waiterName,
    bool isSplit = false,
    int personNumber = 1,
  }) async {
    // Kreiraj PDF dokument
    final pdf = pw.Document();

    // Dodaj stranicu (bez custom fonta)
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) => [
          // Zaglavlje
          pw.Center(
            child: pw.Column(
              children: [
                pw.SizedBox(height: 20),
                pw.Text(
                  'KONOBAR GO',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Kafić',
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 10),
                pw.Divider(),
                pw.SizedBox(height: 10),
              ],
            ),
          ),

          // Informacije o računu
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Račun: ${date.millisecondsSinceEpoch.toString().substring(5)}',
                style: pw.TextStyle(fontSize: 10),
              ),
              pw.Text(
                'Datum: ${date.day}.${date.month}.${date.year}.',
                style: pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Sto: $tableNumber',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                'Vrijeme: ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                style: pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
          if (waiterName != null)
            pw.Text(
              'Konobar: $waiterName',
              style: pw.TextStyle(fontSize: 12),
            ),
          if (isSplit)
            pw.Text(
              'Podjela: Osoba $personNumber',
              style: pw.TextStyle(fontSize: 12),
            ),

          pw.SizedBox(height: 20),

          // Tabela sa stavkama
          _buildItemsTable(items),

          pw.SizedBox(height: 20),
          pw.Divider(),

          // Ukupno
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'UKUPNO ZA PLATITI:',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${total.toStringAsFixed(2)} RSD',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 30),

          // Poruka
          pw.Center(
            child: pw.Text(
              'Hvala vam što ste nas posjetili!\nDobrodošli ponovo!',
              style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic),
              textAlign: pw.TextAlign.center,
            ),
          ),

          pw.SizedBox(height: 20),
        ],
      ),
    );

    // Sačuvaj PDF u temporary folder
    final output = await getTemporaryDirectory();
    final fileName = 'racun_sto_${tableNumber}_${date.millisecondsSinceEpoch}.pdf';
    final file = File('${output.path}/$fileName');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  // Funkcija za dijeljenje PDF-a
  static Future<void> shareReceipt({
    required int tableNumber,
    required List<OrderItem> items,
    required double total,
    required DateTime date,
    String? waiterName,
  }) async {
    final file = await generateReceiptPdf(
      tableNumber: tableNumber,
      items: items,
      total: total,
      date: date,
      waiterName: waiterName,
    );

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Račun za sto $tableNumber - ${total.toStringAsFixed(2)} RSD',
    );
  }

  // Funkcija za štampanje PDF-a
  static Future<void> printReceipt({
    required int tableNumber,
    required List<OrderItem> items,
    required double total,
    required DateTime date,
    String? waiterName,
  }) async {
    final file = await generateReceiptPdf(
      tableNumber: tableNumber,
      items: items,
      total: total,
      date: date,
      waiterName: waiterName,
    );

    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: 'racun_sto_$tableNumber.pdf',
    );
  }

  // Pomoćna funkcija za kreiranje tabele stavki
  static pw.Widget _buildItemsTable(List<OrderItem> items) {
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        // Zaglavlje tabele
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Stavka', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Količina', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Cijena', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Ukupno', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),

        // Stavke
        ...items.map((item) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(item.name),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('${item.quantity}', textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('${item.price.toStringAsFixed(2)} RSD', textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('${item.total.toStringAsFixed(2)} RSD', textAlign: pw.TextAlign.right),
            ),
          ],
        )),
      ],
    );
  }
}