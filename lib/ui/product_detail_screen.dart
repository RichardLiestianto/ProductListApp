import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Impor 'provider' untuk state management
import '../models/product_model.dart'; // Impor model data
import '../providers/cart_provider.dart';

/// Menampilkan semua informasi untuk satu 'product' yang di-tap.
class ProductDetailScreen extends StatelessWidget {
  // Menerima satu objek 'product' dari layar sebelumnya (misal: ProductScreen)
  final Product product;

  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.indigo,
        automaticallyImplyLeading: false, // Menyembunyikan tombol 'back' default, karena dibuat kustom di bawah
      ),
      // Membiarkan 'body' berada di belakang AppBar transparan
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Widget Gambar ---
            Hero(
              // 'tag' ini HARUS sama dengan 'tag' di ProductScreen & CartScreen
              // untuk mengaktifkan animasi transisi gambar.
              tag: 'product-${product.id}',
              child: Container(
                height: 350,
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.only(top: 60), // Margin agar di bawah AppBar
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Image.network(
                  product.image,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // --- Widget Info Teks ---
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "Chip" Kategori Kustom
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Judul Produk
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // Tampilan Rating & Count
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 24,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        // Ambil data 'rate' dari model
                        product.rating.rate.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        // Ambil data 'count' dari model
                        '(${product.rating.count} reviews)',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10), // Jarak dari rating ke harga
                  // Harga Produk
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Deskripsi
                  const Text(
                    'Product Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // --- Tombol Aksi di Bawah ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Tombol 'Back' Kustom
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.indigo,
                  side: const BorderSide(color: Colors.indigo),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Tombol 'Add to Cart' Dinamis
            Expanded(
              flex: 2, // Ukuran 2/3 (lebih besar)
              // Gunakan 'Consumer' untuk status keranjang
              child: Consumer<CartProvider>(
                builder: (context, cart, child) {
                  // Cek apakah produk ini sudah ada di keranjang
                  final bool isInCart = cart.isInCart(product);

                  return ElevatedButton(
                    // Ubah style tombol berdasarkan status 'isInCart'
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isInCart ? Colors.redAccent : Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // Ubah aksi tombol berdasarkan status 'isInCart'
                    onPressed: () {
                      if (isInCart) {
                        // Jika sudah ada, panggil 'remove'
                        cart.remove(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Removed from cart'),
                              backgroundColor: Colors.red,
                            ));
                      } else {
                        // Jika belum ada, panggil 'add'
                        cart.add(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart!'),
                              backgroundColor: Colors.green,
                            ));
                      }
                    },
                    // Ubah teks tombol berdasarkan status 'isInCart'
                    child: Text(
                      isInCart ? 'Remove from Cart' : 'Add to Cart',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}