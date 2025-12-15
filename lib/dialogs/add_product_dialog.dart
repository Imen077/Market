import 'package:bisnis_gede/models/product.dart';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';

class AddProductDialog extends StatefulWidget {
  final VoidCallback onProductAdded;

  const AddProductDialog({Key? key, required this.onProductAdded})
      : super(key: key);

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController kodeController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();
  final TextEditingController kategoriController = TextEditingController();
  final TextEditingController supplierController = TextEditingController();

  void _saveProduk() async {
    if (namaController.text.isEmpty ||
        kodeController.text.isEmpty ||
        stokController.text.isEmpty ||
        hargaController.text.isEmpty ||
        kategoriController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi semua field!')),
      );
      return;
    }

    try {
      final produk = Produk(
        nama: namaController.text,
        kode: kodeController.text,
        stok: int.parse(stokController.text),
        harga: double.parse(hargaController.text),
        kategori: kategoriController.text,
        supplier: supplierController.text.isEmpty ? null : supplierController.text,
        tanggalTambah: DateTime.now(),
      );

      // Initialize database helper di sini
      final dbHelper = DatabaseHelper();
      await dbHelper.init();
      
      await dbHelper.insertProduk(produk);
      widget.onProductAdded();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk ditambahkan')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Produk'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: kodeController,
              decoration: const InputDecoration(labelText: 'Kode'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: stokController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: kategoriController,
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: supplierController,
              decoration: const InputDecoration(labelText: 'Supplier'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _saveProduk,
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    kodeController.dispose();
    stokController.dispose();
    hargaController.dispose();
    kategoriController.dispose();
    supplierController.dispose();
    super.dispose();
  }
}