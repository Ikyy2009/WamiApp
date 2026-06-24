import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../providers/menu_provider.dart';
import '../widgets/target_harian_widget.dart';
import 'detail_transaksi_screen.dart';
import 'login_screen.dart';
import 'pengaturan_screen.dart';
import 'notifikasi_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaksi> _transaksiHariIni = [];
  int _totalHariIni = 0;
  bool _isLoading = true;
  String _namaPemilik = 'Pak Budi';
  String? _fotoPath;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final transaksi = await StorageService.getTransaksiHariIni();
    final total = await StorageService.getTotalHariIni();
    final nama = await AuthService.getNama();
    final foto = await AuthService.getFotoProfil();
    setState(() {
      _transaksiHariIni = transaksi;
      _totalHariIni = total;
      _namaPemilik = nama;
      _fotoPath = foto;
      _isLoading = false;
    });
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  String _menuTerlaris() {
    if (_transaksiHariIni.isEmpty) return '-';
    final Map<String, int> counter = {};
    for (var t in _transaksiHariIni) {
      for (var item in t.items) {
        counter[item.nama] = (counter[item.nama] ?? 0) + item.jumlah;
      }
    }
    if (counter.isEmpty) return '-';
    return counter.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  int _totalItemTerjual() {
    return _transaksiHariIni.fold(
        0, (sum, t) => sum + t.items.fold(0, (s, i) => s + i.jumlah));
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF97316)))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: const Color(0xFFF97316),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeaderArea(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildQuickActions(),
                          const SizedBox(height: 16),
                          const TargetHarianWidget(),
                          const SizedBox(height: 16),
                          _buildTransaksiTerakhir(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderArea() {
    final now = DateTime.now();
    final bulan = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PengaturanScreen(),
                        ),
                      );
                      _loadData();
                    },
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFF97316),
                      backgroundImage: _fotoPath != null
                          ? FileImage(File(_fotoPath!))
                          : null,
                      child: _fotoPath == null
                          ? const Icon(Icons.person,
                              color: Colors.white, size: 24)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat Datang,',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        _namaPemilik,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'WamiApp',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF97316),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Consumer<MenuProvider>(
                    builder: (context, provider, _) {
                      final stokHabis =
                          provider.menuList.where((m) => !m.tersedia).length;
                      return Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_outlined,
                                color: Color(0xFFF97316)),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotifikasiScreen(),
                                ),
                              );
                            },
                          ),
                          if (stokHabis > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '$stokHabis',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.red, size: 22),
                    onPressed: _showLogoutDialog,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF97316),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Penjualan Hari Ini',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${_formatHarga(_totalHariIni)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _infoBadge(Icons.receipt_outlined,
                          '${_transaksiHariIni.length} Transaksi'),
                      const SizedBox(width: 8),
                      _infoBadge(Icons.shopping_bag_outlined,
                          '${_totalItemTerjual()} Item'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${now.day} ${bulan[now.month]} ${now.year}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              MainScreen.globalKey.currentState?.pindahTab(1);
            },
            child: Container(
              height: 130,
              decoration: BoxDecoration(
                color: const Color(0xFF7B3F00),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_shopping_cart_rounded,
                      color: Colors.white, size: 36),
                  SizedBox(height: 8),
                  Text(
                    'Mulai Jualan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  MainScreen.globalKey.currentState?.pindahTab(3);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04), blurRadius: 6),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.bar_chart_rounded,
                            color: Color(0xFFF97316), size: 20),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Laporan',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(
                            '${_transaksiHariIni.length} transaksi',
                            style: const TextStyle(
                                color: Color(0xFFF97316),
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  MainScreen.globalKey.currentState?.pindahTab(2);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04), blurRadius: 6),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.star_rounded,
                            color: Color(0xFFF97316), size: 20),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Terlaris',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                            Text(
                              _menuTerlaris(),
                              style: const TextStyle(
                                  color: Color(0xFFF97316),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransaksiTerakhir() {
    final transaksiTerbaru = _transaksiHariIni.reversed.toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Transaksi Terakhir',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            GestureDetector(
              onTap: () {
                MainScreen.globalKey.currentState?.pindahTab(3);
              },
              child: const Text('Lihat Semua',
                  style: TextStyle(fontSize: 13, color: Color(0xFFF97316))),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_transaksiHariIni.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 48, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                const Text(
                  'Belum ada transaksi hari ini\nMulai jualan sekarang!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount:
                  transaksiTerbaru.length > 5 ? 5 : transaksiTerbaru.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final t = transaksiTerbaru[index];
                final isMakanan = t.items.isNotEmpty &&
                    (t.items.first.nama.toLowerCase().contains('nasi') ||
                        t.items.first.nama.toLowerCase().contains('mie'));

                return ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailTransaksiScreen(transaksi: t),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: isMakanan
                        ? const Color(0xFFFFF0E6)
                        : const Color(0xFFE0EEFF),
                    child: Icon(
                      isMakanan ? Icons.restaurant : Icons.local_cafe,
                      color: isMakanan
                          ? const Color(0xFFF97316)
                          : const Color(0xFF3B82F6),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    t.items.isNotEmpty ? t.items.first.nama : 'Transaksi',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${t.tanggal.hour.toString().padLeft(2, '0')}:${t.tanggal.minute.toString().padLeft(2, '0')} WIB • ${t.metodePembayaran}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: Text(
                    'Rp ${_formatHarga(t.totalHarga)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
