// lib/shopping_item.dart

import 'dart:convert';

class ShoppingItem {
  String name;
  int quantity;
  String category;
  bool isPurchased;

  ShoppingItem({
    required this.name,
    required this.quantity,
    required this.category,
    this.isPurchased = false, // Status default adalah 'Belum Dibeli'
  });

  // Konversi dari Map (yang didapat dari JSON) menjadi objek ShoppingItem
  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      name: map['name'],
      quantity: map['quantity'],
      category: map['category'],
      isPurchased: map['isPurchased'],
    );
  }

  // Konversi dari objek ShoppingItem menjadi Map (untuk disimpan sebagai JSON)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'category': category,
      'isPurchased': isPurchased,
    };
  }

  // Fungsi helper untuk mengubah List<ShoppingItem> menjadi String JSON
  static String encode(List<ShoppingItem> items) => json.encode(
    items
        .map<Map<String, dynamic>>((item) => item.toMap())
        .toList(),
  );

  // Fungsi helper untuk mengubah String JSON menjadi List<ShoppingItem>
  static List<ShoppingItem> decode(String items) =>
      (json.decode(items) as List<dynamic>)
          .map<ShoppingItem>((item) => ShoppingItem.fromMap(item))
          .toList();
}
