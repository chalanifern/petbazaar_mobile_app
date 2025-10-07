import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth_provider.dart';
import 'home.dart';
import 'product_detail.dart';
import 'cart.dart';
import 'profile.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../data_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataProvider dataProvider = DataProvider();
  late Future<List<dynamic>> productsFuture;
  late Future<List<dynamic>> categoriesFuture;

  Position? _currentPosition;
  String _locationMessage = '';

  @override
  void initState() {
    super.initState();
    productsFuture = _loadProducts();
    categoriesFuture = dataProvider.fetchCategoriesFromSSP();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationMessage = 'Location services are disabled.';
      });
      return;
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage = 'Location permission denied.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationMessage = 'Location permission permanently denied.';
      });
      return;
    }

    // Get current position
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _currentPosition = position;
      _locationMessage =
      'Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}';
    });
  }

  Future<List<dynamic>> _loadProducts() async {
    var products = await dataProvider.fetchProductsFromSSP();
    if (products.isNotEmpty) return products;

    products = await dataProvider.fetchProductsFromExternalAPI();
    if (products.isNotEmpty) return products;

    return await dataProvider.loadLocalProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // -------------------- Connectivity Banner --------------------
        StreamBuilder<ConnectivityResult>(
          stream: Connectivity().onConnectivityChanged,
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data == ConnectivityResult.none) {
              return Container(
                color: Colors.red,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                child: const Text(
                  'No internet connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),

        // -------------------- Location Banner --------------------
        if (_locationMessage.isNotEmpty)
          Container(
            color: Colors.blue[100],
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            child: Text(
              'Your location: $_locationMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

        Expanded(
          child: ListView(
            children: [
              // -------------------- Search Bar --------------------
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              // -------------------- Categories --------------------
              SizedBox(
                height: 80,
                child: FutureBuilder<List<dynamic>>(
                  future: categoriesFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final categories = snapshot.data!;
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12),
                          child: Chip(
                            label: Text(category['name'] ?? 'Unknown'),
                            backgroundColor: Colors.orange[200],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // -------------------- Products Grid --------------------
              FutureBuilder<List<dynamic>>(
                future: productsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error loading products'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No products available'));
                  }

                  final products = snapshot.data!;
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/productDetails',
                          arguments: p,
                        ),
                        child: Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 3,
                          child: Column(
                            children: [
                              Expanded(
                                child: p['image'] != null
                                    ? Image.network(p['image'], fit: BoxFit.cover, width: double.infinity)
                                    : const Icon(Icons.pets, size: 80, color: Colors.grey),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p['name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(p['category'] ?? 'Uncategorized', style: const TextStyle(color: Colors.grey)),
                                    Text('\$${p['price'] ?? '0.00'}',
                                        style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
