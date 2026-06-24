import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';
import '../models/transaksi.dart';

class StorageService {
  static const String _menuKey = 'menu_list';
  static const String _transaksiKey = 'transaksi_list';

  // ========================
  // MENU FUNCTIONS
  // ========================

  // Ambil semua menu
  static Future<List<MenuItem>> getMenuList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_menuKey);
    if (jsonStr == null) return _getDefaultMenu();
    final List decoded = jsonDecode(jsonStr);
    return decoded.map((e) => MenuItem.fromJson(e)).toList();
  }

  // Simpan semua menu
  static Future<void> saveMenuList(List<MenuItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_menuKey, jsonStr);
  }

  // Menu default saat pertama kali buka aplikasi
  static List<MenuItem> _getDefaultMenu() {
    return [
      MenuItem(
          id: 'm001',
          nama: 'Nasi Ayam Goreng',
          harga: 15000,
          kategori: 'makanan'),
      MenuItem(
          id: 'm002',
          nama: 'Nasi Telur Dadar',
          harga: 12000,
          kategori: 'makanan'),
      MenuItem(
          id: 'm003', nama: 'Nasi Campur', harga: 18000, kategori: 'makanan'),
      MenuItem(
          id: 'm004', nama: 'Mie Goreng', harga: 13000, kategori: 'makanan'),
      MenuItem(
          id: 'm005',
          nama: 'Nasi Goreng Spesial',
          harga: 20000,
          kategori: 'makanan'),
      MenuItem(
          id: 'm006', nama: 'Es Teh Manis', harga: 5000, kategori: 'minuman'),
      MenuItem(id: 'm007', nama: 'Es Jeruk', harga: 6000, kategori: 'minuman'),
      MenuItem(
          id: 'm008', nama: 'Kopi Hitam', harga: 7000, kategori: 'minuman'),
      MenuItem(id: 'm009', nama: 'Air Putih', harga: 3000, kategori: 'minuman'),
    ];
  }

  // ========================
  // TRANSAKSI FUNCTIONS
  // ========================

  // Ambil semua transaksi
  static Future<List<Transaksi>> getTransaksiList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_transaksiKey);
    if (jsonStr == null) return [];
    final List decoded = jsonDecode(jsonStr);
    return decoded.map((e) => Transaksi.fromJson(e)).toList();
  }

  // Simpan transaksi baru
  static Future<void> tambahTransaksi(Transaksi transaksi) async {
    final list = await getTransaksiList();
    list.add(transaksi);
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_transaksiKey, jsonStr);
  }

  // Ambil transaksi hari ini saja
  static Future<List<Transaksi>> getTransaksiHariIni() async {
    final list = await getTransaksiList();
    final now = DateTime.now();
    return list
        .where((t) =>
            t.tanggal.year == now.year &&
            t.tanggal.month == now.month &&
            t.tanggal.day == now.day)
        .toList();
  }

  // Hitung total pendapatan hari ini
static Future<int> getTotalHariIni() async {
  final list = await getTransaksiHariIni();
  int total = 0;
  for (var t in list) {
    total += t.totalHarga;
  }
  return total;

  }   
}