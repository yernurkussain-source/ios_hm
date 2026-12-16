import 'dart:convert';

import '../data/catalog.dart';
import '../models/product.dart';

class CourierLink {
  const CourierLink._();

  static const int version = 1;

  static const int _maxItems = 6;
  static const int _maxTitle = 40;

  static Uri build({
    required Map<int, int> items,
    required double paidKzt,
    required String customer,
    required String address,
    DateTime? now,
  }) {
    final rows = [
      for (final entry in items.entries.take(_maxItems))
        _row(productById(entry.key), entry.value),
    ];
    final json = {
      'v': version,
      'id': (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000,
      'n': customer,
      'a': address,
      't': _usd(paidKzt),
      'i': rows,
    };
    return Uri(
      scheme: 'narxoz',
      host: 'delivery',
      path: '/import',
      queryParameters: {'d': base64Url.encode(utf8.encode(jsonEncode(json)))},
    );
  }

  static List<Object> _row(Product p, int quantity) => [
        p.title.length > _maxTitle ? p.title.substring(0, _maxTitle) : p.title,
        _usd(p.price),
        quantity,
        if (p.imageUrl.startsWith('http')) p.imageUrl,
      ];

  static double _usd(double kzt) =>
      double.parse((kzt / Product.kztPerUsd).toStringAsFixed(2));

  static Map<String, dynamic> decode(Uri link) => jsonDecode(
        utf8.decode(base64Url.decode(link.queryParameters['d']!)),
      ) as Map<String, dynamic>;
}
