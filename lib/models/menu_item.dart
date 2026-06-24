class MenuItem {
  final String id;
  final String nama;
  final int harga;
  final String kategori;
  bool tersedia;
  String? gambar; // ← BARU

  MenuItem({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    this.tersedia = true,
    this.gambar, // ← BARU
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      nama: json['nama'],
      harga: json['harga'],
      kategori: json['kategori'],
      tersedia: json['tersedia'] ?? true,
      gambar: json['gambar'], // ← BARU
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'kategori': kategori,
      'tersedia': tersedia,
      'gambar': gambar, // ← BARU
    };
  }
}
