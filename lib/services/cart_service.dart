import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class CartService {
  static const cartKey = 'cart_items';
  static const wishlistKey = 'wishlist_items';

  // Save product to cart
  Future<void> addToCart(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(cartKey) ?? [];
    items.add(jsonEncode(product.toJson()));
    await prefs.setStringList(cartKey, items);
  }

  Future<void> addToWishlist(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(wishlistKey) ?? [];
    items.add(jsonEncode(product.toJson()));
    await prefs.setStringList(wishlistKey, items);
  }

  Future<List<Product>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(cartKey) ?? [];
    return items.map((e) => Product.fromJson(jsonDecode(e))).toList();
  }

  Future<List<Product>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(wishlistKey) ?? [];
    return items.map((e) => Product.fromJson(jsonDecode(e))).toList();
  }
}
