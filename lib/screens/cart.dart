import 'package:flutter/material.dart';
import '../services/data_provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final DataProvider dataProvider = DataProvider();
  List<dynamic> cartItems = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final items = await dataProvider.getCart();
    setState(() {
      cartItems = items;
    });
  }

  Future<void> _removeFromCart(int index) async {
    cartItems.removeAt(index);
    await dataProvider.saveCart(List<Map<String, dynamic>>.from(cartItems));
    _loadCart();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item removed from cart')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: Colors.orange[600],
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : ListView.builder(
        itemCount: cartItems.length,
        itemBuilder: (context, index) {
          final item = cartItems[index];
          return ListTile(
            leading: item['image'] != null
                ? Image.network(item['image'], width: 50, height: 50)
                : const Icon(Icons.pets, size: 40, color: Colors.grey),
            title: Text(item['name']),
            subtitle: Text('\$${item['price']}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeFromCart(index),
            ),
          );
        },
      ),
    );
  }
}
