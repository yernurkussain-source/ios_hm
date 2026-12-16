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
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Stream<CourierStatus> watch(int orderId) => FirebaseFirestore.instance
      .collection(collection)
      .doc('$orderId')
      .snapshots()
      .map((doc) => CourierStatus.fromData(doc.data()));
}

class CourierStatus {
  final int step;
  final int? courierNumber;
  final bool isFree;

  const CourierStatus({this.step = 0, this.courierNumber, this.isFree = false});

  static const labels = ['Sent', 'Accepted', 'Picked up', 'Delivered'];
  static const _steps = {'accepted': 1, 'pickedUp': 2, 'delivered': 3};

  factory CourierStatus.fromData(Map<String, dynamic>? data) => CourierStatus(
    step: _steps[data?['status']] ?? 0,
    courierNumber: (data?['courierNumber'] as num?)?.toInt(),
    isFree: data?['isFree'] as bool? ?? false,
  );
}
