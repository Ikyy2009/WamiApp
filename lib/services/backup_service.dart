import 'dart:io';
import 'package:excel/excel.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';

class BackupService {
  static const String _backupFolder = '/storage/emulated/0/Download/WamiApp';

  static Future<BackupResult> backup() async {
    try {
      final transaksiList = await StorageService.getTransaksiList();
      final dir = Directory(_backupFolder);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final now = DateTime.now();
      final tanggal =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final filename = 'WamiApp_Transaksi_$tanggal';

      final xlsxPath = await _saveXlsx(transaksiList, filename);
      final csvPath = await _saveCsv(transaksiList, filename);

      return BackupResult(
        success: true,
        xlsxPath: xlsxPath,
        csvPath: csvPath,
        jumlahTransaksi: transaksiList.length,
      );
    } catch (e) {
      return BackupResult(success: false, error: e.toString());
    }
  }

  static Future<String> _saveXlsx(
      List<Transaksi> transaksiList, String filename) async {
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Transaksi');
    final sheet = excel['Transaksi'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#F97316'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    final headers = [
      'No',
      'Tanggal',
      'Waktu',
      'Item',
      'Qty',
      'Total (Rp)',
      'Metode Bayar',
      'Dibayar (Rp)',
      'Kembalian (Rp)'
    ];

    for (int i = 0; i < headers.length; i++) {
      final cell =
          sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    int rowIndex = 1;
    for (int t = 0; t < transaksiList.length; t++) {
      final transaksi = transaksiList[t];
      for (var item in transaksi.items) {
        final row = [
          IntCellValue(t + 1),
          TextCellValue(
              '${transaksi.tanggal.day}/${transaksi.tanggal.month}/${transaksi.tanggal.year}'),
          TextCellValue(
              '${transaksi.tanggal.hour.toString().padLeft(2, '0')}:${transaksi.tanggal.minute.toString().padLeft(2, '0')}'),
          TextCellValue(item.nama),
          IntCellValue(item.jumlah),
          IntCellValue(transaksi.totalHarga),
          TextCellValue(transaksi.metodePembayaran),
          IntCellValue(transaksi.dibayar),
          IntCellValue(transaksi.kembalian),
        ];

        for (int i = 0; i < row.length; i++) {
          final cell = sheet.cell(
              CellIndex.indexByColumnRow(columnIndex: i, rowIndex: rowIndex));
          cell.value = row[i];
          if (rowIndex % 2 == 0) {
            cell.cellStyle = CellStyle(
              backgroundColorHex: ExcelColor.fromHexString('#FFF5EC'),
            );
          }
        }
        rowIndex++;
      }
    }

    sheet.setColumnWidth(0, 5);
    sheet.setColumnWidth(1, 15);
    sheet.setColumnWidth(2, 10);
    sheet.setColumnWidth(3, 25);
    sheet.setColumnWidth(4, 8);
    sheet.setColumnWidth(5, 15);
    sheet.setColumnWidth(6, 15);
    sheet.setColumnWidth(7, 15);
    sheet.setColumnWidth(8, 15);

    final path = '$_backupFolder/$filename.xlsx';
    final bytes = excel.save();
    if (bytes != null) {
      await File(path).writeAsBytes(bytes);
    }
    return path;
  }

  static Future<String> _saveCsv(
      List<Transaksi> transaksiList, String filename) async {
    final buffer = StringBuffer();
    buffer.writeln(
        'No,Tanggal,Waktu,Item,Qty,Total (Rp),Metode Bayar,Dibayar (Rp),Kembalian (Rp)');

    int no = 1;
    for (var transaksi in transaksiList) {
      for (var item in transaksi.items) {
        final tanggal =
            '${transaksi.tanggal.day}/${transaksi.tanggal.month}/${transaksi.tanggal.year}';
        final waktu =
            '${transaksi.tanggal.hour.toString().padLeft(2, '0')}:${transaksi.tanggal.minute.toString().padLeft(2, '0')}';
        buffer.writeln(
          '$no,'
          '$tanggal,'
          '$waktu,'
          '"${item.nama}",'
          '${item.jumlah},'
          '${transaksi.totalHarga},'
          '${transaksi.metodePembayaran},'
          '${transaksi.dibayar},'
          '${transaksi.kembalian}',
        );
      }
      no++;
    }

    final path = '$_backupFolder/$filename.csv';
    await File(path).writeAsString(buffer.toString());
    return path;
  }
}

class BackupResult {
  final bool success;
  final String? xlsxPath;
  final String? csvPath;
  final int jumlahTransaksi;
  final String? error;

  BackupResult({
    required this.success,
    this.xlsxPath,
    this.csvPath,
    this.jumlahTransaksi = 0,
    this.error,
  });
}
