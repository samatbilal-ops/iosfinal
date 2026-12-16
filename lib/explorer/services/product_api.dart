import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// One error type for the whole UI: a human message + optional HTTP code.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// true -> network problem (offline / timeout), false -> server/data problem
  final bool isOffline;

  const ApiException(this.message, {this.statusCode, this.isOffline = false});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ProductApi {
  static const String baseUrl = 'https://fakestoreapi.com/products';
  static final Uri endpoint = Uri.parse(baseUrl);

  final http.Client _client;
  final Duration timeout;

  /// [client] and [timeout] are injectable so the class can be unit-tested.
  ProductApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  /// GET /products -> all products.
  Future<List<Product>> fetchProducts() => _get(endpoint, _parseList);

  /// GET /products/{id} -> one product (used by deep links).
  Future<Product> fetchProduct(int id) =>
      _get(Uri.parse('$baseUrl/$id'), (body) => _parseOne(body, id));

  /// One place for the request + every error case -> ApiException.
  Future<T> _get<T>(Uri uri, T Function(String body) parse) async {
    try {
      final response = await _client.get(uri).timeout(timeout);

      if (response.statusCode == 200) {
        return parse(response.body);
      } else if (response.statusCode == 404) {
        throw const ApiException(
          'Products were not found (404).',
          statusCode: 404,
        );
      } else if (response.statusCode >= 500) {
        throw ApiException(
          'Server error (${response.statusCode}). Please try again later.',
          statusCode: response.statusCode,
        );
      } else {
        throw ApiException(
          'Unexpected response (${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The request timed out after 10 seconds.',
        isOffline: true,
      );
    } on SocketException {
      // dart:io (Android / iOS): airplane mode, no Wi-Fi, DNS failure.
      throw const ApiException(
        'No internet connection. Check your network and try again.',
        isOffline: true,
      );
    } on http.ClientException {
      // package:http wraps network failures (also the only one on Web).
      throw const ApiException(
        'No internet connection. Check your network and try again.',
        isOffline: true,
      );
    } on FormatException {
      throw const ApiException('The server sent data in an unexpected format.');
    } catch (_) {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }

  List<Product> _parseList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON list');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Product _parseOne(String body, int id) {
    // fakestoreapi answers 200 with an empty body for an unknown id.
    if (body.trim().isEmpty || body.trim() == 'null') {
      throw ApiException('Product #$id was not found.', statusCode: 404);
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return Product.fromJson(decoded);
  }
}
