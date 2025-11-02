import 'dart:convert';

// Helper: Mengubah String JSON menjadi List<Product>
List<Product> productFromJson(String str) =>
    List<Product>.from(json.decode(str).map((x) => Product.fromJson(x)));

/// Mendefinisikan struktur data untuk satu produk.
class Product {
  // Properti final agar data tidak bisa diubah (immutable)
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final Rating rating;

  /// Konstruktor standar untuk membuat objek Product
  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  /// --- Deserialization (JSON -> Objek) ---
  /// Factory constructor untuk membuat instance Product dari sebuah Map (JSON).
  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"],
    title: json["title"],
    price: (json["price"] as num).toDouble(), // Konversi aman, menangani 'int' atau 'double' dari API
    description: json["description"],
    category: json["category"],
    image: json["image"],
    rating: Rating.fromJson(json["rating"]), // Parsing objek nested menggunakan kelas Rating
  );

  /// --- Serialization (Objek -> JSON) ---
  /// Mengubah instance Product kembali menjadi Map.
  /// Penting untuk menyimpan data ke SharedPreferences (fitur simpan keranjang).
  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "price": price,
    "description": description,
    "category": category,
    "image": image,
    "rating": rating.toJson(),
  };
}

/// Mendefinisikan struktur untuk objek 'rating' yang ada di dalam Product.
class Rating {
  final double rate;
  final int count;

  Rating({
    required this.rate,
    required this.count,
  });

  /// Factory 'fromJson' untuk Rating (Deserialization)
  factory Rating.fromJson(Map<String, dynamic> json) => Rating(
    rate: (json["rate"] as num).toDouble(),
    count: json["count"],
  );

  /// Method 'toJson' untuk Rating (Serialization)
  Map<String, dynamic> toJson() => {
    "rate": rate,
    "count": count,
  };
}