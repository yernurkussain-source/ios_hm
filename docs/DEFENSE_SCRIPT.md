# MoodCart + MoodDrop — қорғауға толық сценарий

> Слайдтар ағылшынша болғандықтан, айтатын сөздер де ағылшынша берілген.
> *Курсивпен* жазылғаны — сізге арналған нұсқау (оны дауыстап айтпайсыз).
> Барлығы шамамен **9–10 минут**: слайдтар ~6 мин + live демо ~4 мин.
> Презентация: Present режимі. Спикер жазбалары тек сізге көрінеді.

---

## 0. Қорғауға дейін (15 минут бұрын)

- [ ] **Интернет** ноутбукте де, телефонда да бар (Firebase-ке керек).
- [ ] **Эмулятор** (ноутбук) → **MoodCart** ашық, кірілген, себет бос.
- [ ] **Телефон** → **MoodDrop** ашық, `student@narxoz.kz` / `123456` арқылы кірілген, **Orders** табында тұр.
      *Телефон болмаса: екеуі де эмуляторда (B жоспары, 3-бөлім).*
- [ ] Екі қосымшада да тізім жүктелгеніне көз жеткізіңіз. Эмулятордың интернеті баяу болса, бірінші рет **Retry** басу керек болуы мүмкін.
- [ ] Эмулятор GPS: ⋯ → Location → `43.238949, 76.889709` → **Set location**.
- [ ] VS Code-та ашық тұратын файлдар:
  - MoodCart: `lib/main.dart`, `lib/blocs/cart_bloc.dart`, `lib/models/product.dart`, `lib/services/cloud_orders.dart`
  - MoodDrop: `lib/models/free_order_rule.dart`, `lib/blocs/delivery_bloc.dart`, `lib/services/cloud_orders_listener.dart`
- [ ] Ұшақ режимі **өшірулі** (демода өзіңіз қосасыз).

---

## 1. Слайдтар бойынша сөз (~6 минут)

### 1 — Cover (15 сек)
> Good morning! I'm Kussain Yernur. I built **two apps that work together**: **MoodCart**, a shopping app for the iOS course, and **MoodDrop**, a courier app for the Android course. When a customer pays in MoodCart, the order appears in MoodDrop in about a second.

### 2 — Two apps, one system (25 сек)
> You asked for two different apps that complement each other. MoodCart is the **shop**, MoodDrop is the **delivery app** for its orders. They share one **Firebase Firestore** database: MoodCart writes the order, MoodDrop listens and gets it instantly. Without internet, the same order can be passed with a **QR code**.

### 3 — MoodCart · the shop (20 сек)
> MoodCart groups products by mood — Study, Gym, Travel and Cozy. It has Mood Coins, a reward system, and it's offline-first: close the app and nothing is lost.

### 4 — MoodCart · screens (15 сек)
> The main screens: Discover with search and a Hero animation, the catalog as a list or a grid, the product page with a photo carousel, and the cart, which runs on BLoC.

### 5 — Mood Coins (20 сек)
> Mood Coins is my own idea for the shop. Every order gives cashback that grows with your level, there's a 7-day check-in, missions, and you can pay up to 30% with coins.

### 6 — MoodDrop · every 5th order is free (25 сек)
> MoodDrop's own feature: every order whose number ends with **5** — the 5th, 15th, 25th — is **free** for the customer. Here the courier opens an order from MoodCart and sees: accept it and it becomes order #5, free. The rule is one small class, `n % 10 == 5`, covered by unit tests.

### 7 — MoodDrop · screens (25 сек)
> **Orders**: new orders from the API and from MoodCart, with search and pull-to-refresh. **Free**: the stamp card. **Map**: all orders around Almaty — grey are new, orange are mine, green are mine and free. **Active**: my deliveries and the cash to collect — order five is zero dollars.

### 8 — One order, step by step (25 сек)
> Each courier action is an event in **DeliveryBloc**: AcceptOrder, PickUpOrder, CompleteDelivery. When I press Accept, the **Active badge** updates at once, the order leaves the New list and turns orange on the map — that's multi-screen sync. Navigation is **GoRouter** with five tabs, a login redirect and deep links.

### 9 — Pay in MoodCart — it rings in MoodDrop (15 сек)
> This is what I'll show live. Left: MoodCart after payment says "Sent live". Right: MoodDrop a second later — "New order from MoodCart" with an Open button. These are real screenshots.

### 10 — One collection, one stream (25 сек)
> How it works: after payment MoodCart writes the order to the Firestore `orders` collection. MoodDrop subscribes with **`snapshots()`** — a real-time stream, no polling. If Firebase or the internet is missing, nothing crashes: the apps start normally and the QR code works. The order id is the document id, so there are **no duplicates**.

### 11 — Architecture (20 сек)
> Both projects have the same layers: models, providers and blocs, services, screens and widgets. MoodCart has 44 Dart files, MoodDrop 48. `flutter analyze` shows **zero issues** in both.

### 12 — State management (25 сек)
> In MoodCart the button sends an **AddProductEvent** to **CartBloc**, which updates CartProvider, and every **BlocBuilder** rebuilds — the badge, the catalog and the cart. The rule: `watch` or `select` inside `build`, `read` in callbacks.

### 13 — REST API (25 сек)
> MoodCart loads fakestoreapi.com, MoodDrop loads dummyjson carts and users **in parallel** with `Future.wait`. Three states: loading, success, error with Retry. I read the price `as num`, because the API sends `109` or `109.95` — `as double` would crash on a whole number.

### 14 — Offline (20 сек)
> Both apps save to SharedPreferences as JSON. In `main`, I load it **before `runApp`**, so dark mode is correct from the first frame. MoodDrop also saves accepted orders, their status, photos and the order counter.

### 15 — Security (20 сек)
> Passwords are never stored — only a salt and a **PBKDF2** hash in SQLite, with parameterised queries. The session is in **flutter_secure_storage** — Keychain and KeyStore. Camera and GPS ask for permission; if it's denied forever, we open Settings.

### 16 — Quality (15 сек)
> **94 tests** — 69 in MoodCart, 25 in MoodDrop. In each app a test opens every screen at three sizes and fails on any overflow. Zero analyzer warnings, 27 screens.

### 17 — Bonus (15 сек)
> All four bonuses in **both** apps: secure storage, deep links — `narxoz://store` and `narxoz://delivery` — debounced search, and a custom icon and splash.

### 18 — Live demo (5 сек)
> Now let me show it live.

*→ Эмуляторға және телефонға ауысыңыз. 2-бөлімді орындаңыз.*

### 19 — Thank you (10 сек)
*(демодан кейін)*
> Thank you! Both projects are on GitHub with a README. I'm happy to answer questions about either app.

---

## 2. Live демо (~4 минут): не істеймін → не айтамын

| # | Қайда | Не істеймін | Не айтамын |
|---|---|---|---|
| 1 | MoodCart | Catalog → 2 тауарға **Add** → AppBar белгішесіне нұсқаңыз | "The badge updates at once — one CartBloc for all screens." |
| 2 | MoodCart | **Cloud** табы → ұшақ режимін қосу → тартып жаңарту → қате беті | "No internet — the app doesn't crash, it shows an error." |
| 3 | MoodCart | Ұшақ режимін өшіру → **Retry** | "Back online, Retry — no restart." |
| 4 | MoodCart | Себет → **Pay** → coin терезесі → **Awesome!** | "I pay…" |
| 5 | MoodCart | «Send to courier» → **«Sent live»** жазуын көрсету | "…the order is written to Firestore." |
| 6 | **Телефон** | 🔔 **New order from MoodCart** → телефонды комиссияға көрсету → **OPEN** | "And the courier's phone already has it — about one second." |
| 7 | Телефон | **Accept order** → төменде **Active** белгішесі +1 | "Accept — the Active badge changes immediately." |
| 8 | Телефон | **Picked up** → **Confirm delivery** → фото + GPS | "Proof of delivery: a photo and GPS coordinates." |
| 9 | Телефон | **Free** табы → штамп карта | "Every order ending with 5 is free — here's the stamp card." |
| 10 | Екеуі де | Екі қосымшаны **толық жабу** → қайта ашу | "I close both apps completely… and everything is still here: cart, coins, theme, accepted orders. No login needed." |
| 11 | — | Слайдқа қайту | "That's the demo." |

**Уақыт жетпесе** 1-қадамды және 8-қадамдағы фотоны өткізіп жіберіңіз. **Міндетті қадамдар:** 2–3 (қате беті мен Retry), 5–6 (real-time) және 10 (жабу мен қайта ашу).

---

## 3. Бірдеңе бұзылса

| Жағдай | Не істеймін / не айтамын |
|---|---|
| Телефон жоқ немесе істемейді | **B жоспары:** екеуі де эмуляторда. 5-қадамнан кейін MoodDrop-ты ашасыз, тапсырыс тізімнің басында «MoodCart» белгісімен тұрады. |
| Интернет жоқ | «Offline — scan the QR code» жазуы шығады. MoodDrop-та сканер белгішесін басып, QR-ды сканерлейсіз (немесе бір құрылғыда **Open MoodDrop** басасыз). *"Without internet the QR code carries the same order."* |
| Тапсырыс келмеді | MoodDrop-та тізімді төмен тартып жаңартыңыз. Болмаса, **Open MoodDrop** батырмасын басыңыз. |
| Эмулятор қатып қалды | *"Let me show it on the slides"* деп, 9-слайдтағы нақты скриншоттарды көрсетіңіз. |
| Жауабын білмейтін сұрақ | *"Good question — let me open the file."* деп, файлды ашыңыз (4-бөлімдегі кестеде қай файл екені жазылған). |

---

## 4. Мүмкін сұрақтар (ағылшынша жауап + файл)

### Екі қосымша туралы

**Q: How do the two apps communicate?**
> Through Firebase Firestore. MoodCart writes a document to the `orders` collection after payment; MoodDrop listens with `snapshots()`, a real-time stream. *(MoodCart `lib/services/cloud_orders.dart`, MoodDrop `lib/services/cloud_orders_listener.dart`)*

**Q: What happens without internet?**
> Firebase init is wrapped in try/catch with a timeout, so the app never crashes. The handoff sheet shows "Offline — scan the QR code", and the QR carries the same order as base64 JSON. *(`lib/main.dart`, `lib/services/courier_link.dart`)*

**Q: Why no duplicates if the order is sent twice?**
> The order id is the document id, and MoodDrop's `upsertOrder` replaces an existing order instead of adding it again. There's a test for it. *(MoodDrop `providers/orders_feed_provider.dart`, `test/moodcart_link_test.dart`)*

**Q: Why are both apps on Android today?**
> Both are Flutter, so the same code runs on iOS and Android. MoodCart is designed for iOS, but the iOS Simulator needs a Mac, and I use Windows.

### State

**Q: `watch` vs `read`?**
> `watch` listens — inside `build`, the widget rebuilds on change. `read` reads once — in callbacks. `select` listens to one field only. *(MoodCart `screens/cart_screen.dart`)*

**Q: How does one screen update another screen's badge?**
> Both listen to the same bloc. MoodCart: an event → new CartState → every BlocBuilder rebuilds. MoodDrop: Accept → DeliveryBloc emits → the Active badge rebuilds. *(`blocs/cart_bloc.dart`, `blocs/delivery_bloc.dart`)*

**Q: Why Bloc in MoodDrop and Cubit for login?**
> The courier has several actions — accept, pick up, deliver — each a separate event, easy to test. Login is simple, a Cubit is enough.

**Q: BlocListener vs BlocBuilder?**
> Builder draws widgets; Listener does one-time actions like a SnackBar or navigation. Login uses BlocConsumer, which is both. *(`screens/login_screen.dart`)*

### API, storage, security

**Q: Why `as num` instead of `as double`?**
> JSON numbers can be int or double; `as double` throws on `109`. `num` covers both, then `.toDouble()`. *(`models/product.dart`)*

**Q: How are the three states handled?**
> Loading → spinner; error and no data → message + Retry; data → list with RefreshIndicator. *(MoodCart `screens/cloud_screen.dart`, MoodDrop `providers/orders_feed_provider.dart`)*

**Q: Why no white flash with dark mode?**
> SharedPreferences is loaded before `runApp`, so the first frame already knows the theme. *(`main.dart`)*

**Q: How are passwords stored?**
> Never as text: a random salt + PBKDF2-SHA256 hash, 10,000 rounds; SQL uses `?` parameters. *(`services/user_repository.dart`)*

**Q: Why not keep the session in SharedPreferences?**
> It's a plain file, not encrypted. The session goes to flutter_secure_storage — Keychain / KeyStore. *(`services/session_store.dart`)*

### MoodDrop

**Q: How does the free order rule work?**
> Each accepted order gets the next number from a counter saved on disk. `isFree(n) => n % 10 == 5`. *(`models/free_order_rule.dart`, `blocs/delivery_bloc.dart` → `_onAccept`)*

**Q: How do you get two API requests at once?**
> `Future.wait` runs `/carts` and `/users` in parallel, then joins each cart with its user. *(`services/api_service.dart`)*

**Q: How is delivery proven?**
> `image_picker` takes the photo, `geolocator` adds coordinates; both are saved with the order. Denied permission forever → a Settings button. *(`screens/delivery_proof_screen.dart`)*

**Q: What would you improve next?**
> Firebase Authentication with security rules per user, and push notifications through Cloud Messaging so the courier gets orders even when the app is closed.

---

## 5. Есте сақтайтын сандар

**2** қосымша · **1** Firebase · **~1 с** тапсырыс жету уақыты · **94** тест (69 + 25) · **27** экран · **0** overflow / analyzer ескертуі · **#5, #15, #25** тегін
