import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/favorites_storage.dart';

/// Global favorites store (ChangeNotifier). Every screen reads the same ids,
/// the Favorites badge, the heart icons and the list update together.
/// Saved to disk after every change.
class FavoritesProvider extends ChangeNotifier {
  final FavoritesStorage? _storage;
  final Set<String> _ids;

  FavoritesProvider({FavoritesStorage? storage})
      : _storage = storage,
        _ids = {...?storage?.load()};

  Set<String> get ids => Set.unmodifiable(_ids);
  int get count => _ids.length;
  bool contains(String id) => _ids.contains(id);

  /// Returns true if the product is now a favorite.
  bool toggle(String id) {
    final added = _ids.add(id);
    if (!added) _ids.remove(id);
    final storage = _storage;
    if (storage != null) unawaited(storage.save(_ids));
    notifyListeners();
    return added;
  }
}
