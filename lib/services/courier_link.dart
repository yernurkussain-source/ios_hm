import 'dart:convert';

import '../data/catalog.dart';
import '../models/product.dart';

/// Sends a paid order to the courier app (MoodDrop) WITHOUT a server.
///
/// The order is packed into a link that MoodCart shows as a QR code
/// (MoodDrop scans it) and opens directly when both apps are on one phone:
///
///   `narxoz://delivery/import?d=<base64url(JSON)>`
///
/// JSON: {"v":1,"id":1765550000,"n":"azamat","a":"Abay 10","t":119.8,
///        "i":[["Headphones",59.9,2,"https://..."], ...]}
/// Prices are sent in USD (MoodDrop shows $), MoodCart shows ₸.
class CourierLink {
  const CourierLink._();

  static const int version = 1;

  /// A QR code stays easy to scan only while it is short.
  static const int _maxItems = 6;
  static const int _maxTitle = 40;

  /// [items] = product id -> quantity (CartState.items).
  /// [paidKzt] = what the customer paid in ₸ (after the coins discount).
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
      // Seconds since 1970: unique enough for a demo, fits in a route.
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
        // Only real web pictures can be shown on the other phone.
        if (p.imageUrl.startsWith('http')) p.imageUrl,
      ];

  static double _usd(double kzt) =>
      double.parse((kzt / Product.kztPerUsd).toStringAsFixed(2));

  /// Reads the JSON back (used by the tests).
  static Map<String, dynamic> decode(Uri link) => jsonDecode(
        utf8.decode(base64Url.decode(link.queryParameters['d']!)),
      ) as Map<String, dynamic>;
}
