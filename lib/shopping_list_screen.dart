// lib/shopping_list_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'shopping_item.dart'; // Impor file yang kita buat di Langkah 1

class ShoppingListScreen extends StatefulWidget {
  @override
  _ShoppingListScreenState createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingItem> _shoppingList = [];
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedCategory = 'Makanan'; // Kategori default

  final List<String> _categories = ['Makanan', 'Minuman', 'Elektronik', 'Rumah Tangga', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    _loadShoppingList(); // Muat data saat aplikasi pertama kali dibuka
  }

  // --- Fungsi untuk Data Persisten ---
  Future<void> _loadShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsString = prefs.getString('shopping_list');
    if (itemsString != null && itemsString.isNotEmpty) {
      setState(() {
        _shoppingList = ShoppingItem.decode(itemsString);
      });
    }
  }

  Future<void> _saveShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = ShoppingItem.encode(_shoppingList);
    await prefs.setString('shopping_list', encodedData);
  }

  // --- Fungsi untuk Interaksi Pengguna ---
  void _addItem() {
    final name = _nameController.text;
    final quantity = int.tryParse(_quantityController.text) ?? 0;

    if (name.isNotEmpty && quantity > 0) {
      setState(() {
        _shoppingList.add(ShoppingItem(
          name: name,
          quantity: quantity,
          category: _selectedCategory,
        ));
        _shoppingList.sort((a, b) => a.category.compareTo(b.category));
      });
      _nameController.clear();
      _quantityController.clear();
      _saveShoppingList();
      Navigator.of(context).pop();
    }
  }

  void _togglePurchasedStatus(int index) {
    setState(() {
      _shoppingList[index].isPurchased = !_shoppingList[index].isPurchased;
    });
    _saveShoppingList();
  }

  void _deleteItem(int index) {
    setState(() {
      _shoppingList.removeAt(index);
    });
    _saveShoppingList();
  }

  // --- Fungsi untuk Tampilan (UI) ---
  void _showAddItemDialog() {
    _selectedCategory = 'Makanan'; // Reset kategori ke default

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Tambah Item Baru'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nama Item'), autofocus: true),
                    TextField(controller: _quantityController, decoration: InputDecoration(labelText: 'Jumlah'), keyboardType: TextInputType.number),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: _categories.map((String category) {
                        return DropdownMenuItem<String>(value: category, child: Text(category));
                      }).toList(),
                      onChanged: (newValue) {
                        setDialogState(() {
                          _selectedCategory = newValue!;
                        });
                      },
                      decoration: InputDecoration(labelText: 'Kategori'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Batal')),
                ElevatedButton(onPressed: _addItem, child: Text('Tambah')),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummary() {
    int purchasedCount = _shoppingList.where((item) => item.isPurchased).length;
    int notPurchasedCount = _shoppingList.length - purchasedCount;

    return Card(
      margin: EdgeInsets.all(12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(children: [Text('Total Item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text(_shoppingList.length.toString(), style: TextStyle(fontSize: 20))]),
            Column(children: [Text('Sudah Dibeli', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)), Text(purchasedCount.toString(), style: TextStyle(fontSize: 20, color: Colors.green))]),
            Column(children: [Text('Belum Dibeli', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)), Text(notPurchasedCount.toString(), style: TextStyle(fontSize: 20, color: Colors.orange))]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daftar Belanja'), backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary),
      body: Column(
        children: [
          _buildSummary(),
          Expanded(
            child: _shoppingList.isEmpty
                ? Center(child: Text("Daftar belanja masih kosong.", style: TextStyle(fontSize: 18, color: Colors.grey)))
                : ListView.builder(
              itemCount: _shoppingList.length,
              itemBuilder: (context, index) {
                final item = _shoppingList[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: ListTile(
                    leading: Checkbox(value: item.isPurchased, onChanged: (bool? value) => _togglePurchasedStatus(index)),
                    title: Text(item.name, style: TextStyle(decoration: item.isPurchased ? TextDecoration.lineThrough : TextDecoration.none)),
                    subtitle: Text('Jumlah: ${item.quantity} | Kategori: ${item.category}'),
                    trailing: IconButton(icon: Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteItem(index)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: Icon(Icons.add),
        tooltip: 'Tambah Item',
      ),
    );
  }
}
