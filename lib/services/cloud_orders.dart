import 'package:cloud_firestore/cloud_firestore.dart';

import 'courier_link.dart';

class CloudOrders {
  const CloudOrders._();

  static bool enabled = false;

  static const collection = 'orders';

  static Future<bool> send(Uri link) async {
    if (!enabled) return false;
    final order = CourierLink.decode(link);
    try {
      await FirebaseFirestore.instance
          .collection(collection)
          .doc('${order['id']}')
          .set({
            'd': link.queryParameters['d'],
            'customer': order['n'],
            'address': order['a'],
            'totalUsd': order['t'],
            'items': [
              for (final row in order['i'] as List<dynamic>)
                {'title': row[0], 'priceUsd': row[1], 'quantity': row[2]},
            ],
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false;
    }
  }
}
