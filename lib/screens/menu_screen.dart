import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/menu_provider.dart';
import '../models/menu_item.dart';
import '../services/auth_service.dart';
import 'tambah_menu_screen.dart';
import 'notifikasi_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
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

  List<MenuItem> _filterMenu(List<MenuItem> menus) {
    List<MenuItem> filtered = menus;
    final provider = context.read<MenuProvider>();
    if (provider.selectedKategori != 'Semua') {
      filtered = filtered
          .where((m) => m.kategori == provider.selectedKategori.toLowerCase())
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
              (m) => m.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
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
          Expanded(child: _buildMenuList()),
        ],
      ),
      // ← FAB dengan posisi yang tidak menghalangi item
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahMenuScreen()),
          );
          if (mounted) context.read<MenuProvider>().loadMenu();
        },
        backgroundColor: const Color(0xFFF97316),
        elevation: 4,
        tooltip: 'Tambah Menu',
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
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
        Consumer<MenuProvider>(
          builder: (context, provider, _) {
            final stokHabis =
                provider.menuList.where((m) => !m.tersedia).length;
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Color(0xFFF97316), size: 24),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotifikasiScreen()),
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
                          color: Colors.red, shape: BoxShape.circle),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '$stokHabis',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.search, color: Color(0xFFF97316), size: 28),
          onPressed: () => setState(() => _isSearching = true),
        ),
        const SizedBox(width: 4),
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
    return Consumer<MenuProvider>(
      builder: (context, provider, _) {
        final kategoriList = ['Semua', 'Makanan', 'Minuman'];
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: kategoriList.map((kategori) {
              final isActive = provider.selectedKategori == kategori;
              return GestureDetector(
                onTap: () => provider.setKategori(kategori),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: isActive ? Colors.black : Colors.grey.shade300,
                      width: isActive ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    kategori,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isActive ? FontWeight.bold : FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildMenuList() {
    return Consumer<MenuProvider>(
      builder: (context, provider, _) {
        final menus = _filterMenu(provider.menuList);
        if (menus.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Menu "$_searchQuery" tidak ditemukan'
                      : 'Belum ada menu\nTambah menu dengan tombol +',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          // ← KUNCI FIX: padding bawah 90 supaya item terakhir
          // tidak tertutup oleh tombol FAB
          padding: const EdgeInsets.only(bottom: 90),
          itemCount: menus.length,
          itemBuilder: (context, index) {
            return _buildMenuCard(menus[index], provider);
          },
        );
      },
    );
  }

  Widget _buildMenuCard(MenuItem menu, MenuProvider provider) {
    final isMakanan = menu.kategori == 'makanan';
    final bgColor =
        isMakanan ? const Color(0xFFFFF0E0) : const Color(0xFFE0EEFF);
    final iconColor =
        isMakanan ? const Color(0xFFF97316) : const Color(0xFF3B82F6);
    final icon = isMakanan ? Icons.restaurant : Icons.local_drink;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Foto atau Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: menu.gambar != null
                    ? Image.file(File(menu.gambar!),
                        width: 56, height: 56, fit: BoxFit.cover)
                    : Icon(icon, color: iconColor, size: 28),
              ),
            ),
            const SizedBox(width: 14),

            // Nama & harga
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _highlightText(menu.nama, _searchQuery),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatHarga(menu.harga)}',
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),

            // Toggle tersedia
            Switch(
              value: menu.tersedia,
              onChanged: (_) => provider.toggleTersedia(menu.id),
              activeColor: const Color(0xFFF97316),
            ),

            // ← Menu 3 titik (edit & hapus) — sekarang mudah dicek
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.grey),
              padding: EdgeInsets.zero,
              // posisi popup muncul ke kiri agar tidak terpotong
              position: PopupMenuPosition.under,
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_outlined, size: 18, color: Colors.black87),
                    SizedBox(width: 10),
                    Text('Edit Menu'),
                  ]),
                ),
                const PopupMenuItem(
                  value: 'hapus',
                  child: Row(children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Hapus Menu', style: TextStyle(color: Colors.red)),
                  ]),
                ),
              ],
              onSelected: (value) async {
                if (value == 'edit') {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TambahMenuScreen(menuEdit: menu),
                    ),
                  );
                  if (mounted) provider.loadMenu();
                } else if (value == 'hapus') {
                  _konfirmasiHapus(menu, provider);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _highlightText(String text, String query) {
    if (query.isEmpty) {
      return Text(text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600));
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) {
      return Text(text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600));
    }
    return RichText(
      text: TextSpan(
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: const TextStyle(
                backgroundColor: Color(0xFFFFE0B2), color: Color(0xFFF97316)),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }

  void _konfirmasiHapus(MenuItem menu, MenuProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Menu'),
        content: Text('Yakin ingin hapus "${menu.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.hapusMenu(menu.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${menu.nama} berhasil dihapus'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}
v