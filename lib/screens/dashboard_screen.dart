import 'package:bisnis_gede/models/product.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../dialogs/add_product_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _dbHelper.init();
  }

  int getTotalProduk() {
    return _dbHelper.getAllProduk().length;
  }

  double getTotalNilaiStok() {
    List<Produk> produkList = _dbHelper.getAllProduk();
    double total = 0;
    for (var produk in produkList) {
      total += (produk.stok * produk.harga);
    }
    return total;
  }

  int getTotalStok() {
    List<Produk> produkList = _dbHelper.getAllProduk();
    int total = 0;
    for (var produk in produkList) {
      total += produk.stok;
    }
    return total;
  }

  List<Produk> getProdukStokRendah() {
    List<Produk> produkList = _dbHelper.getAllProduk();
    return produkList.where((p) => p.stok < 10).toList();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Row dengan 3 kartu statistik
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Produk',
                    value: getTotalProduk().toString(),
                    icon: Icons.shopping_bag,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Stok',
                    value: getTotalStok().toString(),
                    icon: Icons.inventory,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Nilai Stok',
                    value: 'Rp ${getTotalNilaiStok().toStringAsFixed(0)}',
                    icon: Icons.attach_money,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Produk dengan stok rendah
            const Text(
              'Produk Stok Rendah (< 10)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            getProdukStokRendah().isEmpty
                ? Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700]),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Semua produk memiliki stok yang cukup',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: getProdukStokRendah().length,
                    itemBuilder: (context, index) {
                      final produk = getProdukStokRendah()[index];
                      return _buildStokRendahCard(produk);
                    },
                  ),
            const SizedBox(height: 20),
            // Top 5 Produk dengan Nilai Stok Tertinggi
            const Text(
              'Top 5 Produk Nilai Stok Tertinggi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildTopNilaiStokList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _showAddProductDialog(context),
      child: const Icon(Icons.add),
    ),
  );
}

void _showAddProductDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AddProductDialog(
      onProductAdded: () {
        setState(() {});
      },
    ),
  );
}
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStokRendahCard(Produk produk) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.warning, color: Colors.red[700], size: 24),
        ),
        title: Text(produk.nama),
        subtitle: Text('Kode: ${produk.kode}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Stok: ${produk.stok}',
            style: TextStyle(
              color: Colors.red[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopNilaiStokList() {
    List<Produk> allProduk = _dbHelper.getAllProduk();
    
    // Urutkan berdasarkan nilai stok (stok × harga) descending
    List<Produk> sorted = List.from(allProduk);
    sorted.sort((a, b) {
      double nilaiA = a.stok * a.harga;
      double nilaiB = b.stok * b.harga;
      return nilaiB.compareTo(nilaiA);
    });

    // Ambil top 5
    List<Produk> top5 = sorted.take(5).toList();

    return top5.isEmpty
        ? Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Belum ada produk',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        : ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: top5.length,
            itemBuilder: (context, index) {
              final produk = top5[index];
              double nilai = produk.stok * produk.harga;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(produk.nama),
                  subtitle: Text(
                    '${produk.stok} unit × Rp ${produk.harga.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Text(
                    'Rp ${nilai.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          );
  }
}