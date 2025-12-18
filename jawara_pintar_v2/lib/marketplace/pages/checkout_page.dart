import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/produk.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/auth_provider.dart';
import '../widgets/rating_dialog.dart';

class CheckoutPage extends StatelessWidget {
  final Produk produk;
  final int jumlahBeli;

  const CheckoutPage({Key? key, required this.produk, required this.jumlahBeli})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final wargaData = authProvider.wargaData;

    if (wargaData == null) {
      return const Scaffold(body: Center(child: Text("Silakan login kembali")));
    }

    final String userNik = wargaData['nik'];
    final double totalHarga = produk.harga * jumlahBeli;
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Konfirmasi Pesanan")),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  "Rincian Produk",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ListTile(
                  title: Text(produk.namaProduk),
                  subtitle: Text(
                    "$jumlahBeli x ${currency.format(produk.harga)}",
                  ),
                  trailing: Text(currency.format(totalHarga)),
                ),
                const Divider(),
                ListTile(
                  title: const Text("Pembeli"),
                  subtitle: Text("NIK: $userNik"),
                ),
              ],
            ),
          ),
          _buildBottomBar(context, totalHarga, userNik),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, double total, String userNik) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Consumer<TransactionProvider>(
        builder: (context, transProvider, _) {
          return ElevatedButton(
            onPressed: transProvider.isLoading
                ? null
                : () async {
                    final success = await transProvider.checkout(
                      buyerNik: userNik,
                      totalHarga: total,
                      items: [
                        {
                          'product_id': produk.id,
                          'jumlah': jumlahBeli,
                          'harga_satuan': produk.harga,
                          'stok_sekarang':
                              produk.stok, // Kirim stok saat ini ke repo
                        },
                      ],
                    );

                    if (success && context.mounted) {
                      _showSuccess(context);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: transProvider.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text("BAYAR SEKARANG - ${currency.format(total)}"),
          );
        },
      ),
    );
  }

  void _showSuccess(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Berhasil"),
        content: const Text("Stok otomatis berkurang dan pesanan dicatat."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    ).then((_) {
      // Tampilkan rating dialog setelah user menutup success dialog
      if (context.mounted) {
        _showRatingDialog(context);
      }
    });
  }

  void _showRatingDialog(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final userNik = authProvider.wargaData?['nik'] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => RatingDialog(
        produk: produk,
        reviewerNik: userNik,
        onSuccess: () {
          // Tutup rating dialog
          Navigator.pop(context);
          // Tunggu sebentar, lalu navigasi ke marketplace/dashboard
          Future.delayed(const Duration(milliseconds: 300), () {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/marketplace/list', // atau '/dashboard' sesuai kebutuhan
                (route) => false,
              );
            }
          });
        },
      ),
    ).then((_) {
      // Jika user lewati rating (tap tombol lewati), langsung navigasi
      if (context.mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/marketplace/list', // atau '/dashboard' sesuai kebutuhan
              (route) => false,
            );
          }
        });
      }
    });
  }
}
