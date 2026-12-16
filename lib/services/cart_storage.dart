import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';

/// Offline cache of the shopping cart: the whole list as ONE JSON string.
class CartStorage {
  static const String cartKey = 'cart_items_json';

  final SharedPreferences _prefs;
  const CartStorage(this._prefs);

  List<CartItem> load() {
    final raw = _prefs.getString(cartKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map(CartItem.tryFromJson).whereType<CartItem>().toList();
    } catch (_) {
      return []; // corrupted JSON -> empty cart, never a crash on cold start
    }
  }

  Future<bool> save(List<CartItem> items) => _prefs.setString(
        cartKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
}
