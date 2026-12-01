import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ProductApi {
  ProductApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  static final url = Uri.parse('https://fakestoreapi.com/products');

  final http.Client _client;
  final Duration timeout;

  Future<List<Product>> fetchProducts() => _get(
    url,
    (json) => (json! as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  /// One product, e.g. for a deep link narxoz://store/product/{id}.
  Future<Product> fetchProduct(int id) =>
      _get(url.replace(path: '${url.path}/$id'), (json) {
        if (json == null) throw const ApiException('Product not found.');
        return Product.fromJson(json as Map<String, dynamic>);
      });

  /// GET + status codes + timeout, mapped to messages a user can read.
  /// [parse] runs inside the try, so a wrong JSON shape is reported too.
  /// An empty 200 body (FakeStore's "unknown id") is passed as null.
  Future<T> _get<T>(Uri uri, T Function(Object? json) parse) async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      switch (response.statusCode) {
        case 200:
          return parse(
            response.body.trim().isEmpty ? null : jsonDecode(response.body),
          );
        case 404:
          throw const ApiException('Products not found (404).');
        case >= 500:
          throw ApiException(
            'Server error (${response.statusCode}). Try again later.',
          );
        default:
          throw ApiException('Unexpected response (${response.statusCode}).');
      }
    } on TimeoutException {
      throw const ApiException('The server took too long (10 s timeout).');
    } on http.ClientException {
      throw const ApiException('No internet connection.');
    } on FormatException {
      throw const ApiException('The server sent invalid data.');
    } on TypeError {
      throw const ApiException('The server sent invalid data.');
    }
  }
}
