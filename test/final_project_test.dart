import 'dart:io' show SocketException;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
// NOTE: "sole_app" must match the `name:` in your pubspec.yaml
import 'package:sole_app/explorer/services/product_api.dart';
import 'package:sole_app/models/product.dart';
import 'package:sole_app/providers/cart_provider.dart';
import 'package:sole_app/providers/favorites_provider.dart';
import 'package:sole_app/services/cart_storage.dart';
import 'package:sole_app/services/favorites_storage.dart';
import 'package:sole_app/utils/debouncer.dart';
import 'package:sole_app/utils/deep_link.dart';

Product _p(String id, double price, {double? oldPrice}) => Product(
      id: id,
      name: 'Shoe $id',
      brand: 'Brand',
      category: 'Sport',
      price: price,
      oldPrice: oldPrice,
      rating: 4.5,
      reviews: 10,
      tags: const ['new', 'run'],
      sizes: const [40, 41, 42],
      description: 'desc',
      imageUrl: 'assets/$id.png',
    );

Future<SharedPreferences> _prefs([Map<String, Object> initial = const {}]) {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  group('Product JSON (cart cache)', () {
    test('round trip keeps every field', () {
      final back = Product.fromJson(_p('a', 99.5, oldPrice: 120).toJson());
      expect(back.id, 'a');
      expect(back.price, 99.5);
      expect(back.oldPrice, 120);
      expect(back.tags, ['new', 'run']);
      expect(back.sizes, [40, 41, 42]);
      expect(back.imageUrl, 'assets/a.png');
    });

    test('int numbers and missing fields do not crash', () {
      final p = Product.fromJson({'id': 'x', 'price': 10, 'reviews': 3});
      expect(p.price, 10.0);
      expect(p.oldPrice, isNull);
      expect(p.sizes, isEmpty);
      expect(p.name, '');
    });
  });

  group('Cart persistence (Kill App & Restart)', () {
    test('cart is restored after a restart', () async {
      final prefs = await _prefs();
      final cart = CartProvider(storage: CartStorage(prefs));
      cart.add(_p('a', 100), quantity: 2, size: 42);
      cart.add(_p('b', 50));
      cart.increment('b');

      // "restart": a brand new provider over the same disk
      final restored = CartProvider(storage: CartStorage(prefs));
      expect(restored.productCount, 2);
      expect(restored.totalQuantity, 4);
      expect(restored.totalPrice, 300);
      expect(restored.items.first.size, 42);
      expect(restored.items.map((i) => i.product.id), ['a', 'b']);
    });

    test('remove and clear are saved too', () async {
      final prefs = await _prefs();
      final cart = CartProvider(storage: CartStorage(prefs));
      cart.add(_p('a', 10));
      cart.add(_p('b', 20));
      cart.remove('a');
      expect(CartProvider(storage: CartStorage(prefs)).productCount, 1);
      cart.clear();
      expect(CartProvider(storage: CartStorage(prefs)).isEmpty, true);
    });

    test('corrupted JSON gives an empty cart, no crash', () async {
      final prefs = await _prefs({CartStorage.cartKey: '{broken'});
      expect(CartProvider(storage: CartStorage(prefs)).isEmpty, true);
    });

    test('one damaged line is skipped, the rest survives', () async {
      final prefs = await _prefs({
        CartStorage.cartKey:
            '[{"product":{"id":"ok","name":"N","price":5},"quantity":2},'
                '{"nonsense":true}]',
      });
      final cart = CartProvider(storage: CartStorage(prefs));
      expect(cart.productCount, 1);
      expect(cart.totalQuantity, 2);
    });

    test('without storage the provider still works (old behaviour)', () {
      final cart = CartProvider();
      cart.add(_p('a', 10));
      expect(cart.totalQuantity, 1);
    });
  });

  group('Favorites persistence', () {
    test('favorites survive a restart', () async {
      final prefs = await _prefs();
      final favs = FavoritesProvider(storage: FavoritesStorage(prefs));
      expect(favs.toggle('a'), true);
      expect(favs.toggle('b'), true);
      expect(favs.toggle('a'), false); // removed again

      final restored = FavoritesProvider(storage: FavoritesStorage(prefs));
      expect(restored.ids, {'b'});
      expect(restored.count, 1);
    });

    test('notifies listeners on toggle', () async {
      final favs = FavoritesProvider(storage: FavoritesStorage(await _prefs()));
      var calls = 0;
      favs.addListener(() => calls++);
      favs.toggle('a');
      favs.toggle('a');
      expect(calls, 2);
    });
  });

  group('Deep links', () {
    test('full narxoz link', () {
      expect(parseProductId('narxoz://store/product/12'), 12);
    });

    test('route names (Android intent / Web hash)', () {
      expect(parseProductId('/product/7'), 7);
      expect(parseProductId('/store/product/7'), 7);
      expect(parseProductId('/product/7/'), 7);
    });

    test('invalid links give null', () {
      expect(parseProductId(''), isNull);
      expect(parseProductId('/product'), isNull);
      expect(parseProductId('/product/abc'), isNull);
      expect(parseProductId('https://store/product/3'), isNull);
      expect(parseProductId('narxoz://store/cart'), isNull);
    });
  });

  group('Debouncer', () {
    test('runs once, after the pause, with the last call', () async {
      final d = Debouncer(delay: const Duration(milliseconds: 40));
      final results = <String>[];
      d.run(() => results.add('a'));
      d.run(() => results.add('ab'));
      d.run(() => results.add('abc'));
      expect(results, isEmpty); // nothing yet: still "typing"
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(results, ['abc']);
      d.dispose();
    });
  });

  group('ProductApi.fetchProduct', () {
    ProductApi api(Future<http.Response> Function(http.Request) h) =>
        ProductApi(client: MockClient(h), timeout: const Duration(seconds: 1));

    test('200 object -> Product', () async {
      final p = await api((req) async {
        expect(req.url.path, endsWith('/products/3'));
        return http.Response(
            '{"id":3,"title":"Bag","price":22,"rating":{"rate":3.5,"count":9}}',
            200);
      }).fetchProduct(3);
      expect(p.id, 3);
      expect(p.price, 22.0);
      expect(p.rating, 3.5);
    });

    test('empty body (unknown id) -> 404 ApiException', () async {
      await expectLater(
        api((_) async => http.Response('', 200)).fetchProduct(999),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 404)),
      );
    });

    test('SocketException (no internet) -> offline ApiException', () async {
      await expectLater(
        api((_) async => throw const SocketException('no route to host'))
            .fetchProduct(1),
        throwsA(isA<ApiException>().having((e) => e.isOffline, 'offline', true)),
      );
    });

    test('network error -> offline ApiException', () async {
      await expectLater(
        api((_) async => throw http.ClientException('down')).fetchProduct(1),
        throwsA(isA<ApiException>().having((e) => e.isOffline, 'offline', true)),
      );
    });
  });
}
