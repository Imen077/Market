class Produk {
  final String nama;
  final String kode;
  final int stok;
  final double harga;
  final String kategori;
  final String? supplier;
  final DateTime tanggalTambah;

  Produk({
    required this.nama,
    required this.kode,
    required this.stok,
    required this.harga,
    required this.kategori,
    this.supplier,
    required this.tanggalTambah,
  });

  // Convert ke JSON
  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'kode': kode,
      'stok': stok,
      'harga': harga,
      'kategori': kategori,
      'supplier': supplier,
      'tanggalTambah': tanggalTambah.toIso8601String(),
    };
  }

  // Convert dari JSON
  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      nama: json['nama'],
      kode: json['kode'],
      stok: json['stok'],
      harga: json['harga'],
      kategori: json['kategori'],
      supplier: json['supplier'],
      tanggalTambah: DateTime.parse(json['tanggalTambah']),
    );
  }
}