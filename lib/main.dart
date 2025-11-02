import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'ui/product_screen.dart';

// 'async' & 'ensureInitialized' diperlukan untuk 'shared_preferences' (save cart)
void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // 'ChangeNotifierProvider' menyediakan 'CartProvider' ke seluruh app
    ChangeNotifierProvider(
      create: (context) => CartProvider(), // Membuat state keranjang
      child: const MyApp(),
    ),
  );
}

// Widget Aplikasi
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 'MaterialApp' adalah widget dasar aplikasi
    return MaterialApp(
      title: 'Flutter Product API',
      theme: ThemeData( // Tema global aplikasi
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          cardTheme: CardThemeData(
            color: Colors.grey[50],
          )),
      debugShowCheckedModeBanner: false, // Hilangkan banner "DEBUG"
      home: const ProductScreen(), // Layar pertama
    );
  }
}