import 'package:flutter/material.dart';
import '../models/transaksi.dart';
import '../services/auth_service.dart';
import 'printer_screen.dart'; // Import ini sekarang akan terpakai

class DetailTransaksiScreen extends StatelessWidget {
  final Transaksi transaksi;
  const DetailTransaksiScreen({super.key, required this.transaksi});

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  String _formatTanggal(DateTime date) {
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
    return '${date.day} ${bulan[date.month]} ${date.year} · '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Transaksi',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      // Menggunakan FutureBuilder agar data Nama & Alamat Warung tampil otomatis
      body: FutureBuilder(
        future: Future.wait([
          AuthService.getNamaWarung(),
          AuthService.getAlamat(),
        ]),
        builder: (context, AsyncSnapshot<List<String>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFFF97316)));
          }

          // Data hasil inputan dari Pengaturan Akun
          final String namaWarung = snapshot.data?[0] ?? 'Warung';
          final String alamatWarung =
              snapshot.data?[1] ?? 'Alamat tidak diatur';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Kartu Struk
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header Warung (Sudah Terhubung ke Inputan Akun)
                      Text(
                        namaWarung,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alamatWarung,
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 16),
                      _buildDashedLine(),
                      const SizedBox(height: 16),

                      // Info Transaksi
                      _buildInfoRow('No. Pesanan',
                          '#T-${transaksi.id.length > 12 ? transaksi.id.substring(1, 13) : transaksi.id}',
                          isBold: true),
                      const SizedBox(height: 8),
                      _buildInfoRow('Waktu', _formatTanggal(transaksi.tanggal)),
                      const SizedBox(height: 8),
                     _buildInfoRow('Metode', transaksi.metodePembayaran),
                      const SizedBox(height: 16),
                      _buildDashedLine(),
                      const SizedBox(height: 16),

                      // Daftar Item
                      ...transaksi.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(item.nama,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15)),
                                    Text('Rp ${_formatHarga(item.subtotal)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15)),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text('x${item.jumlah}',
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 13)),
                                ),
                              ],
                            ),
                          )),

                      _buildDashedLine(),
                      const SizedBox(height: 16),

                      _buildInfoRow('Subtotal',
                          'Rp ${_formatHarga(transaksi.totalHarga)}'),
                      const SizedBox(height: 12),

                      // Total
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total',
                                style: TextStyle(
                                    color: Color(0xFFF97316),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            Text('Rp ${_formatHarga(transaksi.totalHarga)}',
                                style: const TextStyle(
                                    color: Color(0xFFF97316),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      _buildInfoRow(
                          'Dibayar', 'Rp ${_formatHarga(transaksi.dibayar)}'),
                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Kembalian',
                              style: TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                          Text('Rp ${_formatHarga(transaksi.kembalian)}',
                              style: const TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDashedLine(),
                      const SizedBox(height: 16),

                      const Text(
                        'Terima kasih sudah mampir! 😊',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // TOMBOL CETAK STRUK (Sekarang memanggil PrinterScreen)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PrinterScreen(transaksi: transaksi),
                      ),
                    );
                  },
                  icon: const Icon(Icons.print, color: Colors.white),
                  label: const Text(
                    'Cetak Struk Sekarang',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
                const SizedBox(height: 8),

                // Tombol Kembali
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.black54),
                  label: const Text('Kembali',
                      style: TextStyle(color: Colors.black54)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: Colors.black26),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        Text(value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildDashedLine() {
    return Row(
      children: List.generate(
        40,
        (index) => Expanded(
          child: Container(
            height: 1,
            color: index % 2 == 0 ? Colors.grey.shade300 : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
