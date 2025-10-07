import 'package:flutter/material.dart';
import '../services/data_provider.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final DataProvider dataProvider = DataProvider();
  List<dynamic> wishlistItems = [];

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    final items = await dataProvider.getWishlist();
    setState(() {
      wishlistItems = items;
    });
  }

  Future<void> _removeFromWishlist(int index) async {
    wishlistItems.removeAt(index);
    await dataProvider.saveWishlist(
        List<Map<String, dynamic>>.from(wishlistItems));
    _loadWishlist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item removed from wishlist')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Wishlist'),
        backgroundColor: Colors.orange[600],
      ),
      body: wishlistItems.isEmpty
          ? const Center(child: Text('Your wishlist is empty'))
          : ListView.builder(
        itemCount: wishlistItems.length,
        itemBuilder: (context, index) {
          final item = wishlistItems[index];
          return ListTile(
            leading: item['image'] != null
                ? Image.network(item['image'], width: 50, height: 50)
                : const Icon(Icons.pets, size: 40, color: Colors.grey),
            title: Text(item['name']),
            subtitle: Text('\$${item['price']}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeFromWishlist(index),
            ),
          );
        },
      ),
    );
  }
}
