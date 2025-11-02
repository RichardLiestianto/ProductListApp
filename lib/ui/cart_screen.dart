import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Impor 'provider' untuk state management
import '../providers/cart_provider.dart';
import '../models/product_model.dart'; // Impor model (dibutuhkan oleh ProductDetailScreen)
import 'product_detail_screen.dart'; // Impor halaman detail untuk navigasi

/// Menampilkan daftar item yang ada di 'CartProvider'.
class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        // Menyembunyikan tombol 'back' default di AppBar
        automaticallyImplyLeading: false,
      ),
      // Gunakan 'Consumer' untuk "mendengarkan" perubahan dari CartProvider.
      // Widget ini akan otomatis 'rebuild' saat notifyListeners() dipanggil.
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          // Tampilkan UI khusus jika keranjang kosong
          if (cart.items.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          // Jika tidak kosong, tampilkan daftar item
          return ListView.builder(
            itemCount: cart.items.length,
            itemBuilder: (context, index) {
              final product = cart.items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  // 'Hero' widget untuk animasi gambar ke halaman detail
                  leading: Hero(
                    // 'tag' harus sama persis dengan di halaman detail
                    tag: 'product-${product.id}',
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(product.image),
                      backgroundColor: Colors.white,
                    ),
                  ),

                  title: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('\$${product.price.toStringAsFixed(2)}'),

                  // Aksi saat item di-tap: navigasi ke halaman detail
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(product: product),
                      ),
                    );
                  },

                  // Aksi untuk tombol hapus
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_shopping_cart, color: Colors.red),
                    onPressed: () {
                      // Panggil fungsi 'remove' dari provider.
                      // 'listen: false' PENTING di dalam 'onPressed' karena hanya ingin memanggil fungsi
                      Provider.of<CartProvider>(context, listen: false).remove(product);
                      // Tampilkan notifikasi
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.title} removed from cart'),
                            backgroundColor: Colors.red,
                          )
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),

      // 'bottomNavigationBar' untuk menampilkan total dan tombol 'Back'
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 5,
              spreadRadius: 2,
            )
          ],
        ),
        // Gunakan 'Consumer' lagi agar total harga selalu update
        child: Consumer<CartProvider>(
          builder: (context, cart, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol 'Back' kustom
                OutlinedButton.icon(
                  onPressed: () {
                    // Kembali ke layar sebelumnya
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.indigo,
                      side: const BorderSide(color: Colors.indigo),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
                  ),
                ),
                // Tampilan Total Harga
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min, // Agar 'Column' tidak memakan tinggi Row
                  children: [
                    const Text(
                      'Total Price:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      // Ambil total harga dari 'getter' di provider
                      '\$${cart.totalHarga.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700]),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}