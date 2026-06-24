import 'menu_item.dart';

class ItemKeranjang {
  final MenuItem menuItem;
  int jumlah;

  ItemKeranjang({
    required this.menuItem,
    this.jumlah = 1,
  });

  // Hitung subtotal item ini
  int get subtotal => menuItem.harga * jumlah;
}
