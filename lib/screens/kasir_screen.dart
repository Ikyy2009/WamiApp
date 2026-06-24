import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/menu_provider.dart';
import '../providers/cart_provider.dart';
import '../models/menu_item.dart';
import '../services/auth_service.dart';
import 'detail_transaksi_screen.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  String _selectedKategori = 'Semua';
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  String? _fotoPath;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<MenuProvider>().loadMenu();
      _loadFoto();
    });
  }

  Future<void> _loadFoto() async {
    final foto = await AuthService.getFotoProfil();
    setState(() => _fotoPath = foto);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  List<MenuItem> _filterMenu(List<MenuItem> menus) {
    List<MenuItem> filtered = menus.where((m) => m.tersedia).toList();
    if (_selectedKategori != 'Semua') {
      filtered = filtered
          .where((m) => m.kategori == _selectedKategori.toLowerCase())
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((m) =>
              m.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _isSearching ? _buildSearchBar() : _buildNormalBar(),
      body: Column(
        children: [
          _buildKategoriFilter(),
          Expanded(child: _buildMenuGrid()),
          _buildKeranjangPanel(),
        ],
      ),
    );
  }

  AppBar _buildNormalBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFF97316),
            backgroundImage:
                _fotoPath != null ? FileImage(File(_fotoPath!)) : null,
            child: _fotoPath == null
                ? const Icon(Icons.person, color: Colors.white, size: 20)
                : null,
          ),
          const SizedBox(width: 8),
          const Text(
            'WamiApp',
            style: TextStyle(
              color: Color(0xFFF97316),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Color(0xFFF97316), size: 28),
          onPressed: () => setState(() => _isSearching = true),
        ),
        Consumer<CartProvider>(
          builder: (context, cart, _) => cart.keranjang.isEmpty
              ? const SizedBox()
              : IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _showResetDialog(cart),
                ),
        ),
      ],
    );
  }

  AppBar _buildSearchBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.grey),
        onPressed: () {
          setState(() {
            _isSearching = false;
            _searchQuery = '';
            _searchController.clear();
          });
        },
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Cari menu...',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          border: InputBorder.none,
        ),
        style: const TextStyle(fontSize: 16),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
      actions: [
        if (_searchQuery.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
            },
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildKategoriFilter() {
    final kategoriList = ['Semua', 'Makanan', 'Minuman'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: kategoriList.map((k) {
          final isActive = _selectedKategori == k;
          return GestureDetector(
            onTap: () => setState(() => _selectedKategori = k),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFF97316)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                k,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Consumer2<MenuProvider, CartProvider>(
      builder: (context, menuProvider, cartProvider, _) {
        final menus = _filterMenu(menuProvider.menuList);
        if (menus.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off,
                    size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Menu "$_searchQuery" tidak ditemukan'
                      : 'Tidak ada menu tersedia',
                  style: TextStyle(color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.1,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: menus.length,
          itemBuilder: (context, index) {
            return _buildMenuCard(menus[index], cartProvider);
          },
        );
      },
    );
  }

  Widget _buildMenuCard(MenuItem menu, CartProvider cart) {
    final jumlah = cart.getJumlah(menu.id);
    final isMakanan = menu.kategori == 'makanan';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 75,
            decoration: BoxDecoration(
              color: isMakanan
                  ? const Color(0xFFFFF0E0)
                  : const Color(0xFFE0EEFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                  child: menu.gambar != null
                      ? Image.file(
                          File(menu.gambar!),
                          width: double.infinity,
                          height: 75,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Icon(
                            isMakanan
                                ? Icons.restaurant
                                : Icons.local_drink,
                            size: 36,
                            color: isMakanan
                                ? const Color(0xFFF97316)
                                : const Color(0xFF3B82F6),
                          ),
                        ),
                ),
                if (jumlah > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$jumlah',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: _highlightText(menu.nama, _searchQuery),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rp ${_formatHarga(menu.harga)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFF97316),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                jumlah == 0
                    ? GestureDetector(
                        onTap: () => context
                            .read<CartProvider>()
                            .tambahKeKeranjang(menu),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF97316),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 18),
                        ),
                      )
                    : Row(
                        children: [
                          GestureDetector(
                            onTap: () => context
                                .read<CartProvider>()
                                .kurangiDariKeranjang(menu),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.remove,
                                  size: 14, color: Colors.black),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '$jumlah',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context
                                .read<CartProvider>()
                                .tambahKeKeranjang(menu),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF97316),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightText(String text, String query) {
    if (query.isEmpty) {
      return Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) {
      return Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: const TextStyle(
              backgroundColor: Color(0xFFFFE0B2),
              color: Color(0xFFF97316),
            ),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }

  Widget _buildKeranjangPanel() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        if (cart.keranjang.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                const Icon(Icons.shopping_cart_outlined,
                    color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Keranjang masih kosong',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 150),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  itemCount: cart.keranjang.length,
                  itemBuilder: (context, index) {
                    final item = cart.keranjang[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text(
                            '${item.jumlah}x',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF97316),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.menuItem.nama,
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'Rp ${_formatHarga(item.subtotal)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Divider(height: 1, color: Colors.grey.shade100),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        Text(
                          'Rp ${_formatHarga(cart.totalHarga)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showBayarDialog(cart),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF97316),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Bayar Sekarang →',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showResetDialog(CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Keranjang'),
        content: const Text('Yakin ingin mengosongkan keranjang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              cart.resetKeranjang();
              Navigator.pop(context);
            },
            child: const Text('Reset',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showBayarDialog(CartProvider cart) {
    final controller = TextEditingController();
    String metodePembayaran = 'Tunai';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final dibayar =
              int.tryParse(controller.text.replaceAll('.', '')) ?? 0;
          final kembalian = dibayar - cart.totalHarga;
          final isTunai = metodePembayaran == 'Tunai';

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Pembayaran',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Tagihan',
                          style: TextStyle(color: Colors.grey)),
                      Text(
                        'Rp ${_formatHarga(cart.totalHarga)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF97316),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Metode Pembayaran',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _metodePembayaranCard(
                        label: 'Tunai',
                        icon: Icons.payments_outlined,
                        isSelected: metodePembayaran == 'Tunai',
                        onTap: () => setModalState(
                            () => metodePembayaran = 'Tunai'),
                      ),
                      const SizedBox(width: 8),
                      _metodePembayaranCard(
                        label: 'QRIS',
                        icon: Icons.qr_code,
                        isSelected: metodePembayaran == 'QRIS',
                        onTap: () => setModalState(
                            () => metodePembayaran = 'QRIS'),
                      ),
                      const SizedBox(width: 8),
                      _metodePembayaranCard(
                        label: 'Transfer',
                        icon: Icons.account_balance_outlined,
                        isSelected: metodePembayaran == 'Transfer Bank',
                        onTap: () => setModalState(
                            () => metodePembayaran = 'Transfer Bank'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (metodePembayaran == 'Tunai') ...[
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Jumlah Dibayar',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: Color(0xFFF97316)),
                        ),
                      ),
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: 12),
                    if (dibayar >= cart.totalHarga)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Kembalian',
                                style: TextStyle(
                                    color: Color(0xFF16A34A),
                                    fontWeight: FontWeight.bold)),
                            Text(
                              'Rp ${_formatHarga(kembalian)}',
                              style: const TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                  ] else if (metodePembayaran == 'QRIS') ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.grey.shade300),
                            ),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code,
                                    size: 120,
                                    color: Colors.grey.shade400),
                                const SizedBox(height: 8),
                                Text('QR Code QRIS',
                                    style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12)),
                                Text(
                                    '(Ganti dengan gambar QRIS kamu)',
                                    style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 10),
                                    textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Scan QR di atas untuk membayar',
                              style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${_formatHarga(cart.totalHarga)}',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF97316)),
                          ),
                        ],
                      ),
                    ),
                  ] else if (metodePembayaran == 'Transfer Bank') ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Transfer ke rekening:',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                          const SizedBox(height: 12),
                          _bankRow('BCA', '1234567890', 'a.n Pak Budi'),
                          const Divider(height: 20),
                          _bankRow('BRI', '0987654321', 'a.n Pak Budi'),
                          const Divider(height: 20),
                          _bankRow(
                              'Mandiri', '1122334455', 'a.n Pak Budi'),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0E6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Nominal Transfer',
                                    style: TextStyle(
                                        color: Color(0xFFF97316),
                                        fontWeight: FontWeight.bold)),
                                Text(
                                  'Rp ${_formatHarga(cart.totalHarga)}',
                                  style: const TextStyle(
                                      color: Color(0xFFF97316),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          (isTunai && dibayar < cart.totalHarga)
                              ? null
                              : () async {
                                  final bayar = isTunai
                                      ? dibayar
                                      : cart.totalHarga;
                                  final transaksi = await cart.bayar(
                                    bayar,
                                    metodePembayaran: metodePembayaran,
                                  );
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DetailTransaksiScreen(
                                                transaksi: transaksi),
                                      ),
                                    );
                                  }
                                },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: Text(
                        isTunai
                            ? 'Konfirmasi Pembayaran'
                            : 'Tandai Sudah Dibayar ✓',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _metodePembayaranCard({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFFFF0E6)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFF97316)
                  : Colors.grey.shade200,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: isSelected
                      ? const Color(0xFFF97316)
                      : Colors.grey,
                  size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected
                      ? const Color(0xFFF97316)
                      : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bankRow(String bank, String noRek, String atasNama) {
    return Row(
      children: [
        Container(
          width: 60,
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF97316),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(bank,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11),
              textAlign: TextAlign.center),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(noRek,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15)),
            Text(atasNama,
                style: TextStyle(
                    color: Colors.grey.shade500, fontSize: 12)),
          ],
        ),
      ],
    );
  }
}