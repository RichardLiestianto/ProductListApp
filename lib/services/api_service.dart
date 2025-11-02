import 'dart:convert';
import 'package:http/http.dart' as http; // Mengimpor package 'http' untuk melakukan panggilan API (request GET)
import '../models/product_model.dart'; // Mengimpor Model, agar Service tahu cara mengubah JSON menjadi objek Product

/// Bertanggung jawab atas semua panggilan (request) ke API.
class ApiService {
  final String _baseUrl = "https://fakestoreapi.com";

  /// Mengambil daftar nama-nama kategori dari API.
  Future<List<String>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/products/categories'));

      if (response.statusCode == 200) {
        // Sukses: Ubah JSON (String) -> List<dynamic> -> List<String>
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => item.toString()).toList();
      } else {
        // Gagal: Lempar error untuk ditangkap FutureBuilder
        throw Exception('Gagal memuat kategori');
      }
    } catch (e) {
      // Gagal: Error koneksi atau lainnya
      throw Exception('Error: $e');
    }
  }

  /// Mengambil daftar produk dari API berdasarkan 'category' yang dipilih.
  Future<List<Product>> fetchProducts(String category) async {
    try {
      // Menentukan URL endpoint: 'all' atau berdasarkan nama kategori
      final String url = (category == 'all')
          ? '$_baseUrl/products'
          : '$_baseUrl/products/category/$category';

      // Melakukan panggilan (request) GET
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Sukses: Ubah String JSON -> List<Product> (menggunakan helper dari model)
        return productFromJson(response.body);
      } else {
        // Gagal: Lempar error
        throw Exception(
            'Gagal memuat produk (Status: ${response.statusCode})');
      }
    } catch (e) {
      // Gagal: Error koneksi atau lainnya
      throw Exception('Error: $e');
    }
  }
}