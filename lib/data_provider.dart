import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DataProvider {
  // Base URL for SSP API (replace with your SSP API URL)
  final String sspBaseUrl = 'http://16.170.148.172/';

  // ----------------- SSP API -----------------
  Future<List<dynamic>> fetchProductsFromSSP() async {
    try {
      final response = await http.get(Uri.parse('$sspBaseUrl/products'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load products from SSP API');
      }
    } catch (e) {
      print('Error fetching SSP products: $e');
      return [];
    }
  }

  Future<List<dynamic>> fetchCategoriesFromSSP() async {
    try {
      final response = await http.get(Uri.parse('$sspBaseUrl/categories'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load categories from SSP API');
      }
    } catch (e) {
      print('Error fetching SSP categories: $e');
      return [];
    }
  }

  // ----------------- External JSON -----------------
  Future<List<dynamic>> fetchProductsFromExternalAPI() async {
    try {
      final response = await http.get(Uri.parse('https://fakestoreapi.com/products'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load external products');
      }
    } catch (e) {
      print('Error fetching external products: $e');
      return [];
    }
  }

  // ----------------- Local JSON (offline fallback) -----------------
  Future<List<dynamic>> loadLocalProducts() async {
    try {
      final String response = await rootBundle.loadString('assets/products.json');
      return jsonDecode(response);
    } catch (e) {
      print('Error loading local JSON: $e');
      return [];
    }
  }

  // ----------------- Local storage (cart/wishlist) -----------------
  Future<void> saveCart(List<Map<String, dynamic>> cartItems) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('cart', jsonEncode(cartItems));
  }

  Future<List<dynamic>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartString = prefs.getString('cart');
    if (cartString != null) {
      return jsonDecode(cartString);
    }
    return [];
  }

  Future<void> saveWishlist(List<Map<String, dynamic>> wishlistItems) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('wishlist', jsonEncode(wishlistItems));
  }

  Future<List<dynamic>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final String? wishlistString = prefs.getString('wishlist');
    if (wishlistString != null) {
      return jsonDecode(wishlistString);
    }
    return [];
  }
}
