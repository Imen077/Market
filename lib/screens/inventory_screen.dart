import 'package:bisnis_gede/models/product.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../dialogs/add_product_dialog.dart';
import '../dialogs/edit_product_dialog.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Produk> _produkList = [];
  List<Produk> _filteredList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initDatabase();
    _searchController.addListener(_filterProduk);
  }

  Future<void> _initDatabase() async {
    await _dbHelper.init();
    _loadProduk();
  }

  void _loadProduk() {
    final produk = _dbHelper.getAllProduk();
    setState(() {
      _produkList = produk;
      _filteredList = produk;
    });
  }

  void _filterProduk() {
    if (_searchController.text.isEmpty) {
      setState(() => _filteredList = _produkList);
    } else {
      final hasil = _dbHelper.searchProduk(_searchController.text);
      setState(() => _filteredList = hasil);
    }
  }

  void _deleteProduk(int index) {
    _dbHelper.deleteProduk(index);
    _loadProduk();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk dihapus')),
    );
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => AddProductDialog(
        onProductAdded: _loadProduk,
      ),
    );
  }

  void _showEditProductDialog(int index, Produk produk) {
    showDialog(
      context: context,
      builder: (context) => EditProductDialog(
        index: index,
        produk: produk,
        onProductUpdated: _loadProduk,
      ),
    );
  }

  void _showProductDetail(Produk produk) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(produk.nama),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Kode', produk.kode),
            _buildDetailRow('Stok', '${produk.stok} unit'),
            _buildDetailRow('Harga', 'Rp ${produk.harga.toStringAsFixed(0)}'),
            _buildDetailRow('Kategori', produk.kategori),
            if (produk.supplier != null)
              _buildDetailRow('Supplier', produk.supplier!),
            _buildDetailRow(
                'Tanggal',
                '${produk.tanggalTambah.day}/${produk.tanggalTambah.month}/${produk.tanggalTambah.year}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildProductCard(int index, Produk produk) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(produk.nama),
        subtitle: Text('Kode: ${produk.kode} | Stok: ${produk.stok}'),
        trailing: SizedBox(
          width: 100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: () => _showEditProductDialog(index, produk),
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: () => _deleteProduk(index),
              ),
            ],
          ),
        ),
        onTap: () => _showProductDetail(produk),
      ),
    );
  }
@override
Widget build(BuildContext context) {
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari produk...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      Expanded(
        child: _filteredList.isEmpty
            ? Center(
                child: Text(
                  _produkList.isEmpty
                      ? 'Belum ada produk'
                      : 'Produk tidak ditemukan',
                  style: const TextStyle(fontSize: 16),
                ),
              )
            : ListView.builder(
                itemCount: _filteredList.length,
                itemBuilder: (context, index) {
                  final produk = _filteredList[index];
                  final originalIndex = _produkList.indexOf(produk);
                  return _buildProductCard(originalIndex, produk);
                },
              ),
      ),
    ],
  );
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}