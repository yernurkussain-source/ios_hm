import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/auth_cubit.dart';
import 'blocs/cart_bloc.dart';
import 'firebase_options.dart';
import 'screens/deep_link_screen.dart';
import 'screens/login_screen.dart';
import 'blocs/auth_state.dart';
import 'screens/root_screen.dart';
import 'services/cloud_orders.dart';
import 'services/session_store.dart';
import 'services/user_repository.dart';
import 'providers/cart_provider.dart';
import 'providers/diary_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/shop_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Needed before using plugins (SharedPreferences) ahead of runApp().
  WidgetsFlutterBinding.ensureInitialized();
  // Load saved settings first, so the first frame is already dark if needed.
  final prefs = await SharedPreferences.getInstance();
  // sqflite runs on Android, iOS and macOS; elsewhere (web, Windows) only the
  // demo login works.
  const sqlitePlatforms = {
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  };
  final hasSqlite = !kIsWeb && sqlitePlatforms.contains(defaultTargetPlatform);
  // Remembered login (encrypted): reopening the app skips the login screen.
  const session = SessionStore();
  final restoredUser = await session.read();
  // Live orders to the courier app. Never block or crash the start:
  // without Firebase the QR code still works.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 5));
    CloudOrders.enabled = true;
  } catch (_) {
    CloudOrders.enabled = false;
  }
  runApp(
    MoodCartApp(
      prefs: prefs,
      users: hasSqlite ? UserRepository() : null,
      session: session,
      restoredUser: restoredUser,
    ),
  );
}

class MoodCartApp extends StatelessWidget {
  final SharedPreferences prefs;
  final UserRepository? users;
  final SessionStore? session;
  final AuthSuccess? restoredUser;

  const MoodCartApp({
    super.key,
    required this.prefs,
    this.users,
    this.session,
    this.restoredUser,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: prefs),
        ChangeNotifierProvider(create: (_) => CartProvider(prefs)),
        ChangeNotifierProvider(
          create: (context) =>
              ShopState(cart: context.read<CartProvider>(), prefs: prefs),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => NotesProvider(prefs)),
        ChangeNotifierProvider(create: (_) => DiaryProvider(prefs)),
        BlocProvider(
          create: (_) =>
              AuthCubit(users: users, session: session, restored: restoredUser),
        ),
        BlocProvider(
          create: (context) => CartBloc(context.read<CartProvider>()),
        ),
      ],
      child: Selector<SettingsProvider, bool>(
        selector: (_, settings) => settings.darkMode,
        builder: (_, darkMode, _) => MaterialApp(
          title: 'MoodCart',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          darkTheme: buildAppTheme(dark: true),
          themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
          onGenerateRoute: deepLinkRoute, // narxoz://store/product/{id}
          home: restoredUser == null ? const LoginScreen() : const RootScreen(),
        ),
      ),
    );
  }
}
