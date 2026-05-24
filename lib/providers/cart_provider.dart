import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_products.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

const _kCartKey = 'shop_cart_items';

Product? _findProduct(String id) {
  try {
    return kMockProducts.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount =>
      _items.fold(0, (sum, CartItem i) => sum + i.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, CartItem i) => sum + i.lineTotal);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kCartKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _items.clear();
    for (final e in list) {
      final item = CartItem.fromJson(
        Map<String, dynamic>.from(e as Map),
        _findProduct,
      );
      if (item != null) _items.add(item);
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((e) => e.toJson()).toList());
    await prefs.setString(_kCartKey, encoded);
  }

  Future<void> add(Product product, {int quantity = 1}) async {
    final idx = _items.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      _items[idx].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    await _persist();
    notifyListeners();
  }

  Future<void> setQuantity(Product product, int qty) async {
    if (qty < 1) {
      await remove(product);
      return;
    }
    final idx = _items.indexWhere((c) => c.product.id == product.id);
    if (idx < 0) return;
    _items[idx].quantity = qty;
    await _persist();
    notifyListeners();
  }

  Future<void> remove(Product product) async {
    _items.removeWhere((c) => c.product.id == product.id);
    await _persist();
    notifyListeners();
  }

  Future<void> clear() async {
    _items.clear();
    await _persist();
    notifyListeners();
  }
}
