import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:final_project/data/catalog.dart';
import 'package:final_project/screens/deep_link_screen.dart';
import 'package:final_project/screens/product_detail_screen.dart';
import 'package:final_project/services/product_api.dart';

import 'widget_test.dart' show freshApp, pumpSignedIn;

void main() {
  test('link parsing', () {
    expect(productIdFromLink('/product/101'), 101);
    expect(productIdFromLink('narxoz://store/product/7'), 7);
    expect(productIdFromLink('/product/abc'), isNull);
    expect(productIdFromLink('/cart'), isNull);
    expect(productIdFromLink(null), isNull);
  });

  testWidgets('a pushed link opens the local product page', (tester) async {
    await pumpSignedIn(tester, await freshApp());
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/product/${catalog[0].id}');
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.text(catalog[0].title), findsWidgets);
  });

  testWidgets('a Cloud product id is fetched from the API', (tester) async {
    final api = ProductApi(
      client: MockClient((request) async {
        expect(request.url.path, '/products/7');
        return http.Response(
          jsonEncode({'id': 7, 'title': 'Linked Ring', 'price': 10}),
          200,
        );
      }),
    );
    await pumpSignedIn(tester, await freshApp());
    final route = deepLinkRoute(
      const RouteSettings(name: '/product/7'),
      api: api,
    )!;
    tester.state<NavigatorState>(find.byType(Navigator).first).push(route);
    await tester.pumpAndSettle();

    expect(find.text('Linked Ring'), findsWidgets);
  });

  testWidgets('unknown product shows an error with Retry', (tester) async {
    final api = ProductApi(
      client: MockClient((_) async => http.Response('', 200)),
    );
    await pumpSignedIn(tester, await freshApp());
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          deepLinkRoute(const RouteSettings(name: '/product/999'), api: api)!,
        );
    await tester.pumpAndSettle();

    expect(find.text('Product not found.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
