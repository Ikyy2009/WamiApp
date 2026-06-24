import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/item_keranjang.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../services/backup_service.dart';

class CartProvider extends ChangeNotifier {
  List<ItemKeranjang> _keranjang = [];
  bool _isBackingUp = false;

  List<ItemKeranjang> get keranjang => _keranjang;
  bool get isBackingUp => _isBackingUp;

  int get totalHarga {
    return _keranjang.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get totalItem {
    return _keranjang.fold(0, (sum, item) => sum + item.jumlah);
  }

  void tambahKeKeranjang(MenuItem menu) {
    final index = _keranjang.indexWhere((k) => k.menuItem.id == menu.id);
    if (index != -1) {
      _keranjang[index].jumlah++;
    } else {
      _keranjang.add(ItemKeranjang(menuItem: menu));
    }
    notifyListeners();
  }

  void kurangiDariKeranjang(MenuItem menu) {
    final index = _keranjang.indexWhere((k) => k.menuItem.id == menu.id);
    if (index != -1) {
      if (_keranjang[index].jumlah > 1) {
        _keranjang[index].jumlah--;
      } else {
        _keranjang.removeAt(index);
      }
      notifyListeners();
    }
  }

  void hapusDariKeranjang(String menuId) {
    _keranjang.removeWhere((k) => k.menuItem.id == menuId);
    notifyListeners();
  }

  int getJumlah(String menuId) {
    final index = _keranjang.indexWhere((k) => k.menuItem.id == menuId);
    if (index != -1) return _keranjang[index].jumlah;
    return 0;
  }

  void resetKeranjang() {
    _keranjang = [];
    notifyListeners();
  }

  Future<Transaksi> bayar(int dibayar,
      {String metodePembayaran = 'Tunai'}) async {
    final transaksi = Transaksi(
      id: 'T${DateTime.now().millisecondsSinceEpoch}',
      tanggal: DateTime.now(),
      items: _keranjang
          .map((k) => TransaksiItem(
                menuId: k.menuItem.id,
                nama: k.menuItem.nama,
                harga: k.menuItem.harga,
                jumlah: k.jumlah,
              ))
          .toList(),
      totalHarga: totalHarga,
      dibayar: dibayar,
      kembalian: dibayar - totalHarga,
      metodePembayaran: metodePembayaran,
    );

    await StorageService.tambahTransaksi(transaksi);
    resetKeranjang();

    // Auto backup background
    _autoBackup();

    return transaksi;
  }

  Future<void> _autoBackup() async {
    _isBackingUp = true;
    notifyListeners();
    try {
      await BackupService.backup();
    } catch (_) {}
    _isBackingUp = false;
    notifyListeners();
  }
}
