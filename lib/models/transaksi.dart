class TransaksiItem {
  final String menuId;
  final String nama;
  final int harga;
  final int jumlah;

  TransaksiItem({
    required this.menuId,
    required this.nama,
    required this.harga,
    required this.jumlah,
  });

  int get subtotal => harga * jumlah;

  factory TransaksiItem.fromJson(Map<String, dynamic> json) {
    return TransaksiItem(
      menuId: json['menuId'],
      nama: json['nama'],
      harga: json['harga'],
      jumlah: json['jumlah'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuId': menuId,
      'nama': nama,
      'harga': harga,
      'jumlah': jumlah,
    };
  }
}

class Transaksi {
  final String id;
  final DateTime tanggal;
  final List<TransaksiItem> items;
  final int totalHarga;
  final int dibayar;
  final int kembalian;
  final String metodePembayaran; // ← BARU

  Transaksi({
    required this.id,
    required this.tanggal,
    required this.items,
    required this.totalHarga,
    required this.dibayar,
    required this.kembalian,
    this.metodePembayaran = 'Tunai', // ← default Tunai
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: json['id'],
      tanggal: DateTime.parse(json['tanggal']),
      items: (json['items'] as List)
          .map((e) => TransaksiItem.fromJson(e))
          .toList(),
      totalHarga: json['totalHarga'],
      dibayar: json['dibayar'],
      kembalian: json['kembalian'],
      metodePembayaran: json['metodePembayaran'] ?? 'Tunai',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'totalHarga': totalHarga,
      'dibayar': dibayar,
      'kembalian': kembalian,
      'metodePembayaran': metodePembayaran,
    };
  }
}
