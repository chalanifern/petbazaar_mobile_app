import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class DataService {
  final String sspApiBase = 'http://16.170.148.172/'; // replace with actual SSP API

  /// Fetch products from SSP API
  Future<List<Product>> fetchProductsFromApi() async {
    try {
      final response = await http.get(Uri.parse('$sspApiBase/products'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products from SSP API');
      }
    } catch (e) {
      print('Error fetching SSP API: $e');
      return loadProductsFromLocal(); // fallback
    }
  }

  /// Fetch categories from SSP API
  Future<List<String>> fetchCategoriesFromApi() async {
    try {
      final response = await http.get(Uri.parse('$sspApiBase/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e.toString()).toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      print('Error fetching categories API: $e');
      return ['Food', 'Toys', 'Accessories']; // fallback
    }
  }

  /// Load products from local JSON (assets)
  Future<List<Product>> loadProductsFromLocal() async {
    final String response = await rootBundle.loadString('assets/products.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => Product.fromJson(json)).toList();
  }

  /// Save cart/wishlist locally
  Future<void> saveCart(List<int> productIds) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('cart', productIds.map((id) => id.toString()).toList());
  }

  /// Get cart from local storage
  Future<List<int>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('cart') ?? [];
    return ids.map((e) => int.parse(e)).toList();
  }

  /// Save wishlist
  Future<void> saveWishlist(List<int> productIds) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('wishlist', productIds.map((id) => id.toString()).toList());
  }

  /// Get wishlist
  Future<List<int>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('wishlist') ?? [];
    return ids.map((e) => int.parse(e)).toList();
  }
}
