import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../models/transaksi.dart';

class PrinterService {
  // Ambil daftar device Bluetooth yang terpasang
  static Future<List<BluetoothInfo>> getDevices() async {
    final List<BluetoothInfo> devices =
        await PrintBluetoothThermal.pairedBluetooths;
    return devices;
  }

  // Cek apakah sudah terkoneksi
  static Future<bool> isConnected() async {
    return await PrintBluetoothThermal.connectionStatus;
  }

  // Koneksi ke printer
  static Future<bool> connect(String macAddress) async {
    return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
  }

  // Disconnect
  static Future<void> disconnect() async {
    await PrintBluetoothThermal.disconnect;
  }

  // Cetak struk
  static Future<void> cetakStruk({
    required Transaksi transaksi,
    required String namaWarung,
    required String alamat,
    required String noHp,
  }) async {
    String formatHarga(int harga) {
      return harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    }

    String formatTanggal(DateTime date) {
      final bulan = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Ags',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${date.day} ${bulan[date.month]} ${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    List<int> bytes = [];

    // Helper fungsi
    List<int> textLine(String text) =>
        List<int>.from([...text.codeUnits, 10]); // 10 = newline

    // Header
    bytes += textLine('================================');
    bytes +=
        textLine(namaWarung.padLeft(((32 + namaWarung.length) / 2).round()));
    bytes += textLine(alamat.padLeft(((32 + alamat.length) / 2).round()));
    bytes += textLine('Telp: $noHp');
    bytes += textLine('================================');

    // Info transaksi
    bytes += textLine('No: #T-${transaksi.id.substring(1, 9)}');
    bytes += textLine('Tgl: ${formatTanggal(transaksi.tanggal)}');
    bytes += textLine('Metode: Tunai');
    bytes += textLine('--------------------------------');

    // Item
    for (var item in transaksi.items) {
      bytes += textLine(item.nama);
      final detail = '  ${item.jumlah}x Rp ${formatHarga(item.harga)}';
      final subtotalStr = 'Rp ${formatHarga(item.subtotal)}';
      final spaces = 32 - detail.length - subtotalStr.length;
      bytes += textLine(detail + ' ' * (spaces > 0 ? spaces : 1) + subtotalStr);
    }

    bytes += textLine('--------------------------------');

    // Total
    final totalLabel = 'TOTAL';
    final totalStr = 'Rp ${formatHarga(transaksi.totalHarga)}';
    final totalSpaces = 32 - totalLabel.length - totalStr.length;
    bytes += textLine(
        totalLabel + ' ' * (totalSpaces > 0 ? totalSpaces : 1) + totalStr);

    // Dibayar
    final dibayarLabel = 'Dibayar';
    final dibayarStr = 'Rp ${formatHarga(transaksi.dibayar)}';
    final dibayarSpaces = 32 - dibayarLabel.length - dibayarStr.length;
    bytes += textLine(dibayarLabel +
        ' ' * (dibayarSpaces > 0 ? dibayarSpaces : 1) +
        dibayarStr);

    // Kembalian
    final kembaliLabel = 'Kembalian';
    final kembaliStr = 'Rp ${formatHarga(transaksi.kembalian)}';
    final kembaliSpaces = 32 - kembaliLabel.length - kembaliStr.length;
    bytes += textLine(kembaliLabel +
        ' ' * (kembaliSpaces > 0 ? kembaliSpaces : 1) +
        kembaliStr);

    bytes += textLine('================================');
    bytes += textLine('  Terima kasih sudah mampir!  ');
    bytes += textLine('      Sampai jumpa lagi :)    ');
    bytes += textLine('');
    bytes += textLine('');
    bytes += textLine('');

    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
