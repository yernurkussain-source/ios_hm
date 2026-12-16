import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/data/catalog.dart';
import 'package:final_project/main.dart';
import 'package:final_project/screens/product_detail_screen.dart';
import 'package:final_project/screens/profile_screen.dart';
import 'package:final_project/screens/register_screen.dart';
import 'package:final_project/services/user_repository.dart';

import 'widget_test.dart' show pumpSignedIn;

const sizes = {
  'iPhone SE 320x568': Size(320, 568),
  'Pro Max 430x932': Size(430, 932),
  'Tablet 1024x1366': Size(1024, 1366),
};

Future<MoodCartApp> app({bool withCart = false}) async {
  SharedPreferences.setMockInitialValues({
    if (withCart)
      'cart_items': '{"${catalog[0].id}": 2, "${catalog[1].id}": 1}',
  });
  return MoodCartApp(
    prefs: await SharedPreferences.getInstance(),
    users: UserRepository(),
  );
}

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('no overflow on login and register · $name', (tester) async {
      setSize(tester, size);
      await tester.pumpWidget(await app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('No account? Create one'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('no overflow on every tab and pushed screen · $name', (
      tester,
    ) async {
      setSize(tester, size);
      await pumpSignedIn(tester, await app(withCart: true));

      for (final tab in ['Catalog', 'Favorites', 'Profile', 'Feed']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Catalog').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Grid view'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(catalog[0].title).first);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Share'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Shopping cart'));
      await tester.pumpAndSettle();
      expect(find.text('Clear All'), findsOneWidget);
      await back(tester);

      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      for (final entry in [
        'Mood Coins wallet',
        'Notes & Settings Vault',
        'Photo Diary',
      ]) {
        await tester.scrollUntilVisible(
          find.text(entry),
          150,
          scrollable: find
              .descendant(
                of: find.byType(ProfileScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry));
        await tester.pumpAndSettle();
        await back(tester);
      }
    });
  }
}
