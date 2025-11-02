import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Mengimpor 'shared_preferences' untuk mengakses penyimpanan lokal (disk) HP.
import 'dart:convert'; // Mengimpor 'dart:convert' untuk menggunakan json.encode dan json.decode.
import '../models/product_model.dart'; // Mengimpor model data kita agar kelas ini tahu apa itu objek Product.

/// Provider Untuk Keranjang Belanja.
/// Bertindak sebagai "otak" state management untuk keranjang.
/// Menggunakan ChangeNotifier untuk memberi tahu UI (Tampilan) saat data berubah.
class CartProvider extends ChangeNotifier {

  final String _cartKey = 'cartItems'; // Key untuk menyimpan/membaca data dari SharedPreferences

  List<Product> _items = [];  // State (data) utama: Daftar produk di keranjang (tersimpan di RAM)

  /// Constructor: Dipanggil saat provider dibuat (app start)
  CartProvider() {
    _loadCartFromPrefs(); // Langsung muat data keranjang yang tersimpan di disk
  }

  /// Getters
  List<Product> get items => _items;
  int get itemCount => _items.length; // Untuk Badge di AppBar
  double get totalHarga {
    return _items.fold(0.0, (sum, item) => sum + item.price); // Menghitung total harga semua item di keranjang
  }

  /// Membaca (Load) data dari SharedPreferences saat aplikasi dibuka
  Future<void> _loadCartFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getStringList(_cartKey); // Baca data (disimpan sebagai List<String> JSON)

    if (cartData != null) {
      // Ubah kembali: List<String> -> List<Product>
      _items = cartData.map((item) {
        Map<String, dynamic> itemMap = json.decode(item);
        return Product.fromJson(itemMap);
      }).toList();

      // Beri tahu UI bahwa data lama sudah dimuat
      notifyListeners();
    }
  }

  /// Menyimpan (Save) data ke SharedPreferences setiap ada perubahan
  Future<void> _saveCartToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // Ubah: List<Product> -> List<String>
    List<String> cartData = _items.map((item) {
      Map<String, dynamic> itemMap = item.toJson();
      return json.encode(itemMap);
    }).toList();

    await prefs.setStringList(_cartKey, cartData); // Simpan ke disk
  }

  /// Menambah produk ke keranjang
  void add(Product product) {
    _items.add(product);
    _saveCartToPrefs();
    notifyListeners();
  }

  /// Menghapus produk dari keranjang
  void remove(Product product) {
    _items.remove(product);
    _saveCartToPrefs();
    notifyListeners();
  }

  /// Helper untuk mengecek apakah item sudah ada di keranjang
  bool isInCart(Product product) {
    return _items.any((item) => item.id == product.id); // Mencari item berdasarkan ID-nya
  }
}