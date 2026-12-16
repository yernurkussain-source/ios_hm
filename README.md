# MoodCart 🛍️

**Shop by mood.** A cross-platform Flutter shopping app built step by step through
the Narxoz University course *Cross-Platform Mobile Application Development*
(Labs 7–13 + Final Project).

Pick a mood (Study, Gym, Travel, Cozy), browse a local catalog or a live cloud
store, add to a cart that survives app restarts, earn **Mood Coins**, keep notes
and a geotagged photo diary — in light or dark mode.

> Demo account: **`student@narxoz.kz` / `123456`**
> (or create your own account on Android / iOS — stored in SQLite).

---

## 📱 Screenshots

| Login | Discover | Catalog (grid) | Product |
|---|---|---|---|
| <img src="docs/screenshots/login.jpg" width="200" alt="Login screen"> | <img src="docs/screenshots/feed.jpg" width="200" alt="Discover screen with search, Top Pick banner and moods"> | <img src="docs/screenshots/grid.jpg" width="200" alt="Catalog in a two-column grid"> | <img src="docs/screenshots/detail.jpg" width="200" alt="Product page with a photo carousel"> |

| Cart | Mood Coins | Cloud Store (REST API) | Dark mode |
|---|---|---|---|
| <img src="docs/screenshots/cart.jpg" width="200" alt="Cart with coins switch and total"> | <img src="docs/screenshots/coins.jpg" width="200" alt="Mood Coins wallet with level, check-in and missions"> | <img src="docs/screenshots/cloud.jpg" width="200" alt="Cloud Store loaded from FakeStore API"> | <img src="docs/screenshots/dark.jpg" width="200" alt="Discover screen in dark mode"> |

| Send to courier (live) |
|---|
| <img src="docs/screenshots/courier_live.jpg" width="200" alt="Send to courier sheet: Sent live"> |

## ✨ Features

| Area | What it does |
|---|---|
| **Auth (BLoC)** | Login & sign-up with `AuthCubit`, loading / error / success states, “remember me” in encrypted storage, logout |
| **Feed** | Mood filters, sorting, **debounced search**, Hero animation to the product page |
| **Catalog** | `ListView.separated` ⇄ 2-column `GridView.builder`, **pull-to-refresh**, swipe-to-delete with **UNDO** |
| **Cloud Store** | Live REST API ([FakeStore](https://fakestoreapi.com/products)) with **Loading → Success → Error + Retry** |
| **Product page** | `PageView` photo carousel with dots + `1 / 3` counter, share sheet with deep link, sticky *Add to Cart* |
| **Cart (BLoC)** | `CartBloc` events, live AppBar badge on every screen, quantities, coins discount, demo checkout |
| **Mood Coins** | Levels (Bronze → Platinum), daily check-in streak, missions, history, reward animation |
| **Notes Vault** | Notes, username and dark mode saved with `SharedPreferences` + JSON |
| **Photo Diary** | Camera / gallery (`image_picker`), GPS (`geolocator`), runtime permissions, offline feed |
| **Deep links** | `narxoz://store/product/{id}` opens the product (local or fetched from the API) |
| **Courier handoff** | After checkout the order goes live to the courier app **MoodDrop** through **Firebase Firestore**, and the courier's status (Accepted → Picked up → Delivered) comes back live; offline the order is queued and sent automatically |
| **Branding** | Custom app icon and native splash (light + dark) |

## 🏗️ Architecture

```
lib/
├── main.dart            # loads storage before runApp(), MultiProvider, theme, routes
├── blocs/               # AuthCubit + CartBloc (events / states with Equatable)
├── providers/           # ChangeNotifier stores: cart, shop (coins, favorites), settings, notes, diary
├── models/              # Product (fromJson/toJson), NoteItem, DiaryEntry, coins
├── services/            # ProductApi (http), UserRepository (SQLite), SessionStore (secure storage)
├── data/                # local catalog + money() formatter
├── screens/             # 14 screens (login, root tabs, detail, cart, vault, diary, …)
├── widgets/             # reusable UI: product card, image, glass, coin, empty state
└── theme/               # AppPalette ThemeExtension (light + dark)
```

**State flow** — one source of truth per feature, shared by every screen:

```
UI ──event──▶ CartBloc ──▶ CartProvider (data + disk) ──notify──▶ CartBloc ──state──▶ BlocBuilder (badge, catalog, cart)
UI ──read()─▶ ShopState / SettingsProvider ──notifyListeners()──▶ watch()/select() rebuild + save to disk
```

- `context.watch` / `context.select` / `BlocBuilder` inside `build`, `context.read` inside callbacks.
- Every store reads from disk in its constructor and writes on every change
  → **kill the app and reopen: cart, coins, favorites, notes, theme are restored.**

## 🧰 Tech stack

| Purpose | Package |
|---|---|
| State management | `provider`, `flutter_bloc`, `equatable` |
| Networking | `http` |
| Local storage | `shared_preferences`, `sqflite`, `flutter_secure_storage`, `path_provider` |
| Device hardware | `image_picker`, `geolocator`, `permission_handler` |
| Security | `crypto` (salted PBKDF2-SHA256 password hashes) |
| Live orders to MoodDrop | `firebase_core`, `cloud_firestore`, `qr_flutter`, `url_launcher` |
| Branding | `flutter_launcher_icons`, `flutter_native_splash` |

## 🚀 Run it

```bash
flutter pub get
flutter run            # Android emulator / phone recommended
```

- **Web / Windows:** everything works except SQLite sign-up and the camera/GPS diary
  (use the demo account).
- **Release APK:** `flutter build apk --release`

### Try the deep link (Android)

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/101"
```

### Try GPS on the emulator

Emulator ⋯ → *Location* → `43.238949, 76.889709` (Almaty) → **Set location**.

## 🛵 MoodCart ↔ MoodDrop

MoodCart is the shop (iOS), **MoodDrop Courier** is the delivery app (Android).
They share one **Firebase Firestore** database, both ways:

1. Checkout in MoodCart → the order is written to the `orders` collection
   (`services/cloud_orders.dart`). MoodDrop listens with `snapshots()` and shows
   "🔔 New order from MoodCart" about a second later.
2. The courier accepts / picks up / delivers → MoodDrop updates `status` on the same
   document, and the **Send to courier** sheet in MoodCart shows it live:
   Sent → Accepted → Picked up → Delivered (and "🎉 Your order #5 is free!").
3. No internet? Firestore keeps the write in a local queue
   (`hasPendingWrites`) and sends it automatically when the phone is online.

The order travels as one base64url JSON value `d` (`services/courier_link.dart`).
Prices are sent in USD (₸ ÷ 500). Firebase start is wrapped in `try/catch` +
timeout, so the app never crashes without it.

## 🧪 Tests

```bash
flutter analyze   # no issues
flutter test      # 67 tests
```

Highlights: JSON parsing & HTTP status codes (mocked client), cold-restart persistence,
BLoC state sequences, SQLite accounts (in-memory), deep links, and a
**responsive test that opens every screen at 320×568, 430×932 and 1024×1366
and fails on any RenderFlex overflow**.

## 📚 Course labs → where to look

| Lab | Topic | Main files |
|---|---|---|
| 7 | Navigation, tabs, passing data | `screens/root_screen.dart`, `screens/product_detail_screen.dart` |
| 8 | Lists, grids, gestures | `screens/catalog_screen.dart` |
| 9 | Provider global cart | `providers/cart_provider.dart` |
| 10 | REST API + 3 UI states | `services/product_api.dart`, `screens/cloud_screen.dart` |
| 11 | SharedPreferences + JSON | `providers/settings_provider.dart`, `providers/notes_provider.dart` |
| 12 | BLoC & Cubit | `blocs/` |
| 13 | Camera, GPS, permissions | `screens/photo_diary_screen.dart` |

## 🔐 Security notes

- Passwords are never stored: each user gets a random salt and a PBKDF2-SHA256 hash.
- SQL queries use parameters (`where: 'email = ?'`) — no SQL injection.
- The login session is kept in Keychain / Android KeyStore, not in plain
  `SharedPreferences`.
- Accounts live on the device only (demo). A production app would use a server
  (e.g. Firebase Auth) and store only a token.
