import 'package:bisnis_gede/models/product.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class EditProductDialog extends StatefulWidget {
  final int index;
  final Produk produk;
  final VoidCallback onProductUpdated;

  const EditProductDialog({
    Key? key,
    required this.index,
    required this.produk,
    required this.onProductUpdated,
  }) : super(key: key);

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  late TextEditingController namaController;
  late TextEditingController stokController;
  late TextEditingController hargaController;
  late TextEditingController kategoriController;
  late TextEditingController supplierController;

  @override
  void initState() {
    super.initState();
    namaController = TextEditingController(text: widget.produk.nama);
    stokController = TextEditingController(text: widget.produk.stok.toString());
    hargaController = TextEditingController(
      text: widget.produk.harga.toString(),
    );
    kategoriController = TextEditingController(text: widget.produk.kategori);
    supplierController = TextEditingController(
      text: widget.produk.supplier ?? '',
    );
  }

  void _updateProduk() async {
    try {
      final produk = Produk(
        nama: namaController.text,
        kode: widget.produk.kode,
        stok: int.parse(stokController.text),
        harga: double.parse(hargaController.text),
        kategori: kategoriController.text,
        supplier: supplierController.text.isEmpty
            ? null
            : supplierController.text,
        tanggalTambah: widget.produk.tanggalTambah,
      );

      // Initialize database helper di sini
      final dbHelper = DatabaseHelper();
      await dbHelper.init();

      await dbHelper.updateProduk(widget.index, produk);
      widget.onProductUpdated();
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Produk diupdate')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Produk'),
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
        ElevatedButton(onPressed: _updateProduk, child: const Text('Update')),
      ],
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    stokController.dispose();
    hargaController.dispose();
    kategoriController.dispose();
    supplierController.dispose();
    super.dispose();
  }
}
