import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../services/storage_service.dart';

class MenuProvider extends ChangeNotifier {
  List<MenuItem> _menuList = [];
  String _selectedKategori = 'Semua';

  List<MenuItem> get menuList => _menuList;
  String get selectedKategori => _selectedKategori;

  // Filter menu berdasarkan kategori
  List<MenuItem> get filteredMenu {
    if (_selectedKategori == 'Semua') return _menuList;
    return _menuList
        .where((m) => m.kategori == _selectedKategori.toLowerCase())
        .toList();
  }

  // Load menu dari storage
  Future<void> loadMenu() async {
    _menuList = await StorageService.getMenuList();
    notifyListeners();
  }

  // Tambah menu baru
  Future<void> tambahMenu(MenuItem menu) async {
    _menuList.add(menu);
    await StorageService.saveMenuList(_menuList);
    notifyListeners();
  }

  // Edit menu yang sudah ada
  Future<void> editMenu(MenuItem menu) async {
    final index = _menuList.indexWhere((m) => m.id == menu.id);
    if (index != -1) {
      _menuList[index] = menu;
      await StorageService.saveMenuList(_menuList);
      notifyListeners();
    }
  }

  // Hapus menu
  Future<void> hapusMenu(String id) async {
    _menuList.removeWhere((m) => m.id == id);
    await StorageService.saveMenuList(_menuList);
    notifyListeners();
  }

  // Toggle tersedia/tidak tersedia
  Future<void> toggleTersedia(String id) async {
    final index = _menuList.indexWhere((m) => m.id == id);
    if (index != -1) {
      _menuList[index].tersedia = !_menuList[index].tersedia;
      await StorageService.saveMenuList(_menuList);
      notifyListeners();
    }
  }

  // Ganti filter kategori
  void setKategori(String kategori) {
    _selectedKategori = kategori;
    notifyListeners();
  }
}
