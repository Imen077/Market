import 'dart:convert';
import 'package:bisnis_gede/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static const String _key = 'produk_list';
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Simpan produk
  Future<void> insertProduk(Produk produk) async {
    final p = await prefs;
    List<Produk> produkList = getAllProduk();
    produkList.add(produk);
    
    List<String> jsonList = produkList.map((item) => jsonEncode(item.toJson())).toList();
    await p.setStringList(_key, jsonList);
  }

  // Ambil semua produk
  List<Produk> getAllProduk() {
    if (_prefs == null) return [];
    List<String> jsonList = _prefs!.getStringList(_key) ?? [];
    return jsonList.map((json) => Produk.fromJson(jsonDecode(json))).toList();
  }

  // Update produk
  Future<void> updateProduk(int index, Produk produk) async {
    final p = await prefs;
    List<Produk> produkList = getAllProduk();
    if (index >= 0 && index < produkList.length) {
      produkList[index] = produk;
      
      List<String> jsonList = produkList.map((item) => jsonEncode(item.toJson())).toList();
      await p.setStringList(_key, jsonList);
    }
  }

  // Hapus produk
  Future<void> deleteProduk(int index) async {
    final p = await prefs;
    List<Produk> produkList = getAllProduk();
    if (index >= 0 && index < produkList.length) {
      produkList.removeAt(index);
      
      List<String> jsonList = produkList.map((item) => jsonEncode(item.toJson())).toList();
      await p.setStringList(_key, jsonList);
    }
  }

  // Cari produk
  List<Produk> searchProduk(String query) {
    List<Produk> produkList = getAllProduk();
    return produkList
        .where((p) =>
            p.nama.toLowerCase().contains(query.toLowerCase()) ||
            p.kode.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}