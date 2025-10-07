import 'package:flutter/material.dart';
import '../data_provider.dart';

class ProductDetailsPage extends StatelessWidget {
  final DataProvider dataProvider = DataProvider();

  const ProductDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Receive the product data passed via Navigator
    final Map<String, dynamic> product =
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name'] ?? 'Product Details'),
        backgroundColor: Colors.orange[600],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Product Image
            product['image'] != null
                ? Image.network(product['image'], height: 250, fit: BoxFit.cover)
                : const Icon(Icons.pets, size: 150, color: Colors.grey),
            const SizedBox(height: 10),

            // Product Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? 'No Name',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product['category'] ?? 'Uncategorized',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${product['price'] ?? '0.00'}',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text(
                    product['description'] ?? 'No description available.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  // Add to Cart & Wishlist Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final cart = await dataProvider.getCart();
                          if (!cart.any((item) => item['id'] == product['id'])) {
                            cart.add({
                              'id': product['id'],
                              'name': product['name'],
                              'price': product['price'],
                              'image': product['image'],
                            });
                            await dataProvider.saveCart(
                                List<Map<String, dynamic>>.from(cart));
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Added to cart')));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Already in cart')));
                          }
                        },
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text('Add to Cart'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final wishlist = await dataProvider.getWishlist();
                          if (!wishlist.any((item) => item['id'] == product['id'])) {
                            wishlist.add({
                              'id': product['id'],
                              'name': product['name'],
                              'price': product['price'],
                              'image': product['image'],
                            });
                            await dataProvider.saveWishlist(
                                List<Map<String, dynamic>>.from(wishlist));
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Added to wishlist')));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Already in wishlist')));
                          }
                        },
                        icon: const Icon(Icons.favorite),
                        label: const Text('Wishlist'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
