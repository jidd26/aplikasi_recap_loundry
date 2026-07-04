import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'laundry_state.dart';

class ExportService {
  static final _formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  static Future<void> exportToPdf(
      List<CustomerOrder> orders, 
      List<TransactionItem> transactions, 
      List<StockItem> stockItems) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Laporan Harian Loundry', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.Text(DateFormat('dd MMMM yyyy').format(DateTime.now()), style: const pw.TextStyle(fontSize: 12)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          
          pw.Text('1. Rekap Pesanan Pelanggan (Hari Ini)', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          
          if (orders.isEmpty)
            pw.Text('Belum ada pesanan hari ini.', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic))
          else
            pw.TableHelper.fromTextArray(
              context: context,
              headers: ['Waktu', 'Customer', 'Layanan / Produk', 'Total Bayar'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 9),
              data: orders.map((o) {
                final servicesStr = o.services.map((s) => "${s['type']} (${s['details']})").join('\n');
                final productsStr = o.shopItems.map((p) => "${p['name']} x${p['qty']}") .join('\n');
                final allItems = [servicesStr, productsStr].where((s) => s.isNotEmpty).join('\n');
                return [o.time, o.customerName, allItems, _formatter.format(o.totalPrice)];
              }).toList(),
            ),
          
          pw.SizedBox(height: 25),
          pw.Text('2. Arus Kas / Transaksi (Hari Ini)', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          
          if (transactions.isEmpty)
            pw.Text('Belum ada riwayat transaksi.', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic))
          else
            pw.TableHelper.fromTextArray(
              context: context,
              headers: ['Waktu', 'Judul', 'Keterangan', 'Jumlah', 'Tipe'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 9),
              data: transactions.map((t) {
                return [t.time, t.title, t.subtitle, _formatter.format(t.amount), t.isIncome ? 'Masuk' : 'Keluar'];
              }).toList(),
            ),

          pw.SizedBox(height: 25),
          pw.Text('3. Rekap Stok Barang Gudang (Akhir Shift)', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          
          pw.TableHelper.fromTextArray(
            context: context,
            headers: ['Nama Barang', 'Sisa Stok', 'Satuan'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 9),
            data: stockItems.map((s) => [s.name, s.quantity.toString(), s.unit]).toList(),
          ),
          
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Total Saldo Kas Toko:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                  pw.Text(_formatter.format(LaundryState().totalBalance),
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Rekap_Laporan_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
    );
  }

  static Future<void> exportToCsv(
      List<CustomerOrder> orders, 
      List<TransactionItem> transactions,
      List<StockItem> stockItems) async {
    final StringBuffer csvBuffer = StringBuffer();
    csvBuffer.write('\uFEFF');

    csvBuffer.writeln('=== LAPORAN PESANAN CUSTOMER ===');
    csvBuffer.writeln('Waktu,Nama Customer,Detail Layanan/Produk,Total Bayar');
    for (final o in orders) {
      final allItems = [o.services.map((s) => "${s['type']} (${s['details']})"), o.shopItems.map((p) => "${p['name']} x${p['qty']}")].expand((x) => x).join('; ');
      csvBuffer.writeln('${o.time},${o.customerName.replaceAll(',', ' ')},${allItems.replaceAll(',', ' ').replaceAll('\n', ' ')},${o.totalPrice}');
    }
    
    csvBuffer.writeln('\n=== ARUS KAS ===');
    csvBuffer.writeln('Waktu,Judul,Keterangan,Jumlah,Tipe');
    for (final t in transactions) {
      csvBuffer.writeln('${t.time},${t.title.replaceAll(',', ' ')},${t.subtitle.replaceAll(',', ' ')},${t.amount},${t.isIncome ? 'Masuk' : 'Keluar'}');
    }

    csvBuffer.writeln('\n=== REKAP STOK GUDANG ===');
    csvBuffer.writeln('Nama Barang,Sisa Stok,Satuan');
    for (final s in stockItems) {
      csvBuffer.writeln('${s.name},${s.quantity},${s.unit}');
    }

    final csvBytes = Uint8List.fromList(csvBuffer.toString().codeUnits);
    await Printing.sharePdf(
      bytes: csvBytes,
      filename: 'Rekap_Laporan_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
    );
  }
}