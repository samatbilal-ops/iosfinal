import 'package:shared_preferences/shared_preferences.dart';

/// Favorite product ids (a plain `List<String>` is supported natively).
class FavoritesStorage {
  static const String favoritesKey = 'favorite_product_ids';

  final SharedPreferences _prefs;
  const FavoritesStorage(this._prefs);

  Set<String> load() => (_prefs.getStringList(favoritesKey) ?? const <String>[])
      .toSet();

  Future<bool> save(Set<String> ids) =>
      _prefs.setStringList(favoritesKey, ids.toList());
}
