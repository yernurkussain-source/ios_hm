import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/blocs/auth_cubit.dart';
import 'package:final_project/blocs/auth_state.dart';
import 'package:final_project/main.dart';
import 'package:final_project/screens/login_screen.dart';
import 'package:final_project/screens/profile_screen.dart';
import 'package:final_project/screens/root_screen.dart';
import 'package:final_project/services/session_store.dart';

import 'widget_test.dart' show pumpSignedIn;

/// Like main(): read the remembered user first, then build the app.
Future<MoodCartApp> coldStart() async {
  const session = SessionStore();
  return MoodCartApp(
    prefs: await SharedPreferences.getInstance(),
    session: session,
    restoredUser: await session.read(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('login is remembered, logout forgets it', () async {
    const session = SessionStore();
    final cubit = AuthCubit(session: session);
    await cubit.login(AuthCubit.demoEmail, AuthCubit.demoPassword);
    await Future<void>.delayed(Duration.zero);
    expect(
      await session.read(),
      const AuthSuccess('student', AuthCubit.demoEmail),
    );

    cubit.logout();
    await Future<void>.delayed(Duration.zero);
    expect(await session.read(), isNull);
    await cubit.close();
  });

  test('broken saved session counts as logged out', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_session': 'not json'});
    expect(await const SessionStore().read(), isNull);
  });

  testWidgets('reopening the app skips login; after logout it asks again', (
    tester,
  ) async {
    // First run: log in normally.
    await pumpSignedIn(tester, await coldStart(), tab: 'Profile');

    // "Kill" and reopen: lands straight on the main screen.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await coldStart());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RootScreen), findsOneWidget);

    // Log out, reopen: login screen again.
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Log out'),
      150,
      scrollable: find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Bring it to the top: at the bottom edge the floating nav bar covers it.
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await coldStart());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
