import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // state management (keranjang)
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart'; // Halaman detail
import 'cart_screen.dart'; // Halaman keranjang

/// ProductScreen (Halaman Beranda)
class ProductScreen extends StatefulWidget {
  const ProductScreen({Key? key}) : super(key: key);

  @override
  _ProductScreenState createState() => _ProductScreenState();
}

/// --- State (Data & Logika) untuk ProductScreen ---
class _ProductScreenState extends State<ProductScreen> {
  // Instance Service Layer
  final ApiService _apiService = ApiService();
  // State: Data Future dari API
  late Future<List<String>> _categoriesFuture;
  Future<List<Product>>? _productsFuture;

  // State: Kategori & pencarian saat ini
  String _selectedCategory = 'all';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  /// Dipanggil saat widget dibuat
  @override
  void initState() {
    super.initState();
    // 1. Ambil data API
    _categoriesFuture = _apiService.fetchCategories();
    _productsFuture = _apiService.fetchProducts(_selectedCategory);
    // 2. Ambil perubahan di search bar
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  /// Dipanggil saat widget dihancurkan
  @override
  void dispose() {
    _searchController.dispose(); // Membersihkan controller
    super.dispose();
  }

  /// Dipanggil saat 'chip' kategori di-tap
  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      _productsFuture = _apiService.fetchProducts(_selectedCategory); // Ambil data baru
      _searchController.clear(); // Kosongkan search
      _searchQuery = '';
    });
  }

  /// Helper: Mengubah nama kategori (String) menjadi Ikon
  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'electronics':
        return Icons.laptop_chromebook_outlined;
      case 'jewelery':
        return Icons.diamond_outlined;
      case "men's clothing":
        return Icons.male_outlined;
      case "women's clothing":
        return Icons.female_outlined;
      case 'all':
        return Icons.apps_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  /// Fungsi 'build' utama: Merender UI layar
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Latar belakang abu - abu
      appBar: AppBar(
        title: const Text('Product List App',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true, // Judul di tengah
        backgroundColor: Colors.white,
        elevation: 0, // Tanpa bayangan
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              // 'Badge' menampilkan 'cart.itemCount'
              return Badge(
                label: Text(cart.itemCount.toString()),
                isLabelVisible: cart.itemCount > 0,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
                  onPressed: () {
                    // Navigasi ke CartScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const CartScreen()),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      // Body: Header di atas, Grid di bawah
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(), // Widget Header Kustom (Filter + Search)
          Expanded(child: _buildProductGrid()), // Widget Grid Produk
        ],
      ),
    );
  }

  /// Widget: Membangun 'Header Block' (Categories + Search Bar)
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration( // Dekorasi header
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [ // Bayangan
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul "Categories"
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Categories',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // List Kategori
          _buildCategoryFilters(),
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Widget: Membangun list kategori horizontal
  Widget _buildCategoryFilters() {
    // 'FutureBuilder' menangani state (loading, error, data) dari API
    return FutureBuilder<List<String>>(
      future: _categoriesFuture, // Data Future<List<String>>
      builder: (context, snapshot) {
        // State Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
              height: 80, child: const Center(child: LinearProgressIndicator()));
        }
        // State Error
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        // State Sukses (Data)
        if (snapshot.hasData) {
          final categories = ['all'] + snapshot.data!;
          return Container(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal, // Horizontal list
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = category == _selectedCategory;
                final icon = _getIconForCategory(category);

                // Panggil helper untuk 1 'chip'
                return _buildCategoryChip(icon, category, isSelected, () {
                  _onCategorySelected(category);
                });
              },
            ),
          );
        }
        return Container(height: 80); // Fallback
      },
    );
  }

  /// Helper: Membangun satu 'chip' kategori (Ikon + Teks)
  Widget _buildCategoryChip(IconData icon, String text, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0), // Jarak
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 85,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Kotak Ikon (animasi ganti warna)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.indigo : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: isSelected ? Colors.white : Colors.indigo,
                ),
              ),
              const SizedBox(height: 5),
              // Teks Kategori
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.indigo : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              )
            ],
          ),
        ),
      ),
    );
  }

  /// Widget: Membangun grid produk utama
  Widget _buildProductGrid() {
    // 'FutureBuilder' menangani state (loading, error, data) dari API
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        // State Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        // State Error
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        // State Sukses (Data)
        if (snapshot.hasData) {
          final products = snapshot.data!;
          // Logika Filter Pencarian
          final filteredProducts = products.where((product) {
            final titleLower = product.title.toLowerCase();
            final searchLower = _searchQuery.toLowerCase();
            return titleLower.contains(searchLower);
          }).toList();

          if (filteredProducts.isEmpty) {
            return const Center(
                child: Text('No products found in this category.'));
          }

          // Tampilkan Grid
          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            // Otomatis menyesuaikan jumlah kolom berdasarkan lebar layar
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200.0, // Maks 200px per item
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
              childAspectRatio: 0.65, // Rasio P:L (perbaikan overflow)
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              // Tampilkan 1 kartu produk
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProductDetailScreen(product: product),
                    ),
                  );
                },
                child: Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 'Hero' untuk animasi gambar
                      Hero(
                        tag: 'product-${product.id}',
                        child: AspectRatio(
                          aspectRatio: 1 / 1, // Gambar kotak
                          child: Container(
                            height: 160,
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            color: Colors.white,
                            child: Image.network(
                              product.image,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) =>
                              progress == null
                                  ? child
                                  : const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  )),
                            ),
                          ),
                        ),
                      ),
                      // 'Expanded' + 'Spacer' untuk merapikan teks
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(), // Mendorong harga ke bawah
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: Colors.green[800],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }

        // Fallback
        return const Center(child: Text('Loading products...'));
      },
    );
  }
}