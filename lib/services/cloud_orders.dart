import 'package:cloud_firestore/cloud_firestore.dart';

import 'courier_link.dart';

/// Sends a paid order to MoodDrop LIVE through Firebase Firestore.
/// MoodDrop listens to the same `orders` collection and shows the order
/// a second later. Without Firebase (tests, no internet) the QR code
/// in the handoff sheet still works.
class CloudOrders {
  const CloudOrders._();

  /// Set by main() once Firebase.initializeApp() succeeded.
  static bool enabled = false;

  static const collection = 'orders';

  /// Writes the order; the document id is the order id, so sending
  /// the same order again (address changed) just updates it.
  /// Returns false if Firebase is off or the write failed.
  static Future<bool> send(Uri link) async {
    if (!enabled) return false;
    final order = CourierLink.decode(link);
    try {
      await FirebaseFirestore.instance
          .collection(collection)
          .doc('${order['id']}')
          .set({
            // What MoodDrop reads (same format as the QR code).
            'd': link.queryParameters['d'],
            // Readable copy, so the order is easy to show in the Firebase console.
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
