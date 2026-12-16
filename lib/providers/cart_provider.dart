import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_storage.dart';

// Existing screens import CartItem from here.
export '../models/cart_item.dart';

/// Global cart state. Every screen that reads it is rebuilt automatically
/// after notifyListeners(), so Catalog and Cart are always in sync.
///
/// With a [CartStorage] the cart is restored from disk on start and saved
/// after every change ("Kill App & Restart" keeps the cart).
class CartProvider extends ChangeNotifier {
  // Map keeps insertion order -> the cart shows items in the order they were added.
  final Map<String, CartItem> _items = {};
  final CartStorage? _storage;

  CartProvider({CartStorage? storage}) : _storage = storage {
    for (final item in storage?.load() ?? const <CartItem>[]) {
      _items[item.product.id] = item;
    }
  }

  // ---------- Read-only state ----------
  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;
  int get productCount => _items.length;

  /// Number shown in the AppBar badge (sum of all quantities).
  int get totalQuantity => _items.values.fold(0, (sum, i) => sum + i.quantity);

  double get totalPrice => _items.values.fold(0.0, (sum, i) => sum + i.subtotal);

  bool contains(String id) => _items.containsKey(id);
  int indexOf(String id) => _items.keys.toList().indexOf(id);

  /// Save to disk, then tell the UI.
  void _commit() {
    final storage = _storage;
    if (storage != null) unawaited(storage.save(_items.values.toList()));
    notifyListeners();
  }

  // ---------- Actions ----------

  /// Catalog "Add to Cart" toggle. Returns true if the product is now in the cart.
  bool toggle(Product product) {
    if (contains(product.id)) {
      _items.remove(product.id);
      _commit();
      return false;
    }
    _items[product.id] = CartItem(product: product);
    _commit();
    return true;
  }

  /// Used by the detail screen (quantity + size).
  void add(Product product, {int quantity = 1, int? size}) {
    final existing = _items[product.id];
    if (existing != null) {
      existing.quantity += quantity;
      existing.size = size ?? existing.size;
    } else {
      _items[product.id] = CartItem(
        product: product,
        quantity: quantity,
        size: size,
      );
    }
    _commit();
  }

  void increment(String id) {
    final item = _items[id];
    if (item == null) return;
    item.quantity++;
    _commit();
  }

  void decrement(String id) {
    final item = _items[id];
    if (item == null || item.quantity <= 1) return;
    item.quantity--;
    _commit();
  }

  /// Removes one product. Returns the removed line (for UNDO).
  CartItem? remove(String id) {
    final removed = _items.remove(id);
    if (removed != null) _commit();
    return removed;
  }

  /// UNDO for remove(): puts the line back at its old position.
  void insertAt(int index, CartItem item) {
    final entries = _items.entries.toList();
    final at = index < 0 ? 0 : (index > entries.length ? entries.length : index);
    entries.insert(at, MapEntry(item.product.id, item));
    _items
      ..clear()
      ..addEntries(entries);
    _commit();
  }

  /// "Clear All". Returns the removed lines (for UNDO).
  List<CartItem> clear() {
    final removed = List<CartItem>.of(_items.values);
    _items.clear();
    _commit();
    return removed;
  }

  /// UNDO for clear().
  void restore(Iterable<CartItem> lines) {
    for (final line in lines) {
      _items[line.product.id] = line;
    }
    _commit();
  }
}
