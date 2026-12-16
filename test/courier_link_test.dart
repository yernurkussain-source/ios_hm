import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/catalog.dart';
import 'package:final_project/models/product.dart';
import 'package:final_project/services/cloud_orders.dart';
import 'package:final_project/services/courier_link.dart';

void main() {
  test('order is packed into a narxoz://delivery/import link', () {
    final first = allProducts.first;
    final link = CourierLink.build(
      items: {first.id: 2},
      paidKzt: first.price * 2,
      customer: 'azamat',
      address: 'Zhandosov 55',
      now: DateTime.fromMillisecondsSinceEpoch(1765550000000),
    );

    expect(link.scheme, 'narxoz');
    expect(link.host, 'delivery');
    expect(link.path, '/import');

    final json = CourierLink.decode(link);
    expect(json['v'], 1);
    expect(json['id'], 1765550000);
    expect(json['n'], 'azamat');
    expect(json['a'], 'Zhandosov 55');

    final row = (json['i'] as List).single as List;
    expect(
      row[0],
      first.title.length > 40 ? first.title.substring(0, 40) : first.title,
    );
    expect(row[1], closeTo(first.price / Product.kztPerUsd, 0.01));
    expect(row[2], 2);
    expect(json['t'], closeTo(first.price * 2 / Product.kztPerUsd, 0.01));
  });

  test('big carts are limited so the QR code stays scannable', () {
    final items = {for (final p in allProducts) p.id: 1};
    final json = CourierLink.decode(
      CourierLink.build(
        items: items,
        paidKzt: 1000,
        customer: 'a',
        address: 'b',
      ),
    );
    expect((json['i'] as List).length, lessThanOrEqualTo(6));
  });

  test('courier status from MoodDrop is read step by step', () {
    expect(CourierStatus.fromData(null).step, 0);
    expect(CourierStatus.fromData({'d': 'x'}).step, 0);
    expect(CourierStatus.fromData({'status': 'accepted'}).step, 1);
    expect(CourierStatus.fromData({'status': 'pickedUp'}).step, 2);
    final done = CourierStatus.fromData({
      'status': 'delivered',
      'courierNumber': 5,
      'isFree': true,
    });
    expect(done.step, 3);
    expect(done.courierNumber, 5);
    expect(done.isFree, isTrue);
    expect(done.pending, isFalse);
    expect(CourierStatus.fromData({'d': 'x'}, pending: true).pending, isTrue);
  });
}
