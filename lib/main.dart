// lib/main.dart

import 'package:flutter/material.dart';
import 'shopping_list_screen.dart'; // Impor file yang kita buat di Langkah 2

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daftar Belanja',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug
      home: ShoppingListScreen(), // Mengatur screen ini sebagai halaman utama
    );
  }
}
