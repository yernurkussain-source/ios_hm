# MoodCart + MoodDrop — қорғау сценарийі (Final Exam, Variant 0)

> Емтихан тәртібі: **5–7 минут** = 3–4 мин live демо + 2–3 мин кодпен сұрақ-жауап.
> Презентация талап етілмейді, сондықтан слайдтар тек **~40 секундтық кіріспеге** керек.
> Айтатын сөздер ағылшынша. *Курсивпен* жазылғаны — сізге арналған нұсқау.
> Екі жобаны бірге қорғайсыз. Ұстаздан алдын ала сұраңыз: «Екі жобаға шамамен 8–10 минут бола ма?»

---

## 0. Емтиханға дейін

### 1-кезең: репозиторий (бір күн бұрын)
- [ ] **MoodCart** → `github.com/yernurkussain-source/ios_hm`: public, 10+ commit, README-де скриншоттар.
- [ ] **MoodDrop** → **жеке public репозиторий**, 10+ commit, README-де скриншоттар.
- [ ] Соңғы өзгерістердің бәрі push жасалған (Firebase, README скриншоттары).

### 15 минут бұрын
- [ ] **Интернет** ноутбукте де, телефонда да бар.
- [ ] **Эмулятор** → **MoodCart** ашық, кірілген, себет бос.
- [ ] **Телефон** → **MoodDrop** ашық, `student@narxoz.kz` / `123456` арқылы кірілген, **Orders** табында тұр.
      *Телефон болмаса: екеуі де эмуляторда (3-бөлім).*
- [ ] Екі қосымшада тізім жүктелген. Эмулятордың интернеті баяу болса, **Retry** басыңыз.
- [ ] **VS Code**-та екі жоба екі терезеде ашық, `lib/` папкасы жайылып тұр.
- [ ] Презентация **Present** режимінде, 1-слайдта тұр.

---

## 1. Кіріспе: 3 слайд (~40 сек)

**Слайд 1 — Cover**
> Good morning! I'm Kussain Yernur. I built **two apps that work together**: **MoodCart**, a shop for the iOS course, and **MoodDrop**, a courier app for the Android course.

**Слайд 2 — Two apps, one system**
> They share one **Firebase Firestore** database. MoodCart writes the order, MoodDrop listens with a real-time stream, and the courier's status comes back to MoodCart. Without internet, the order waits on the phone and is sent automatically when the connection is back. Both are Flutter, so I'm showing them on Android today.

**Слайд 3 — Pay in MoodCart, it rings in MoodDrop**
> This is the key moment. Let me show it live.

*→ Эмуляторға ауысыңыз. (Слайд 4 — демо жоспары. Оны экранда қалдырсаңыз да болады.)*

---

## 2. Live демо (~3 мин 20 сек)

| # | Қайда | Не істеймін | Не айтамын | Рубрика |
|---|---|---|---|---|
| 1 | MoodCart | Catalog → list ⇄ grid → төмен тартып жаңарту | "Catalog: list or grid, pull to refresh." | UI 6 + 6 |
| 2 | MoodCart | 2 тауарға **Add** → AppBar белгішесі → себетті ашу | "The badge updates at once — one CartBloc shared by all screens." | State 8 |
| 3 | MoodCart | **Cloud** табы → спиннер → тізім | "Real REST API — FakeStore. Loading, then success." | API 6 |
| 4 | MoodCart | **Ұшақ режимі** → тартып жаңарту → қате беті | "No internet — it doesn't crash, it shows an error." | API 8 |
| 5 | MoodCart | Ұшақ режимін өшіру → **Retry Connection** | "Back online, Retry — no restart." | API 8 |
| 6 | MoodCart | Себет → **Pay** → **Awesome!** → «**Sent live**». Парақты **жаппаңыз**, трекер көрініп тұрсын | "I pay — the order goes to Firestore…" | — |
| 7 | **Телефон** | 🔔 **New order from MoodCart** → телефонды көрсету → **OPEN** | "…and the courier already has it. About one second." | ⭐ |
| 8 | Телефон → эмулятор | **Accept order** → эмулятордағы MoodCart трекері «**Accepted**» болады → телефонда **Picked up** → трекер «**Picked up**» | "It works both ways: the courier accepts — the customer sees it live in MoodCart." | State 8 |
| 9 | Екеуі де | Profile → **Dark mode** қосу (MoodCart) | "I switch to dark mode." | Storage 5 |
| 10 | Екеуі де | **Екеуін толық жабу** (Recent apps → свайп) → қайта ашу | "Kill & restart: no login, dark theme, cart, coins, accepted orders — all restored." | Storage 6 + 4 |

**Уақыт жетпесе** 1-қадамды және 8-қадамдағы Free табын өткізіп жіберіңіз.
**Міндетті қадамдар:** 3–5 (3 күй), 7 (real-time) және 10 (Kill & Restart).

---

## 3. Кодты көрсету: `lib/` (~30 сек, 3-кезең)

*VS Code → MoodCart терезесі → `lib/` папкасын жаю:*
> The project is modular: **models** for data, **providers** and **blocs** for state, **services** for the API, SQLite, secure storage and Firestore, **screens** and **widgets** for the UI. No single-file code. MoodDrop has the same structure, plus **core** for the router and theme.

*Alt+Tab → MoodDrop терезесін 2 секунд көрсетіңіз. Содан кейін сұрақтарды күтесіз.*

---

## 4. Сұрақтар Q1–Q5: файлды ашыңыз, жолды көрсетіңіз

> Сұрақты естіген соң **Ctrl+P** басып, файлдың атын жазыңыз, содан кейін **Ctrl+G** басып, жол нөміріне өтіңіз.

### Q1 — `emit` / `notifyListeners` қайда шақырылады? Equatable не үшін керек?
- **MoodCart:** `lib/blocs/cart_bloc.dart:13` → `emit(...)`, `lib/blocs/cart_state.dart:3` → `extends Equatable`, `:15` → `props`
- **MoodDrop:** `lib/blocs/delivery_bloc.dart:76` → `emit(next)`, `lib/blocs/delivery_state.dart:7`, Provider: `lib/providers/orders_feed_provider.dart:50` → `notifyListeners()`
> "`emit` gives the UI a new **immutable** state. With **Equatable** states are compared by value: if the new state equals the old one, BlocBuilder doesn't rebuild. Immutability means nobody changes the state behind the bloc's back."

### Q2 — `onPressed` ішінде неге `read`, `watch` емес?
- **MoodCart:** `lib/screens/catalog_screen.dart:302` → `onPressed: () => context.read<CartBloc>().add(...)`
- **MoodDrop:** `lib/screens/delivery_proof_screen.dart:86` → `context.read<DeliveryBloc>()`, салыстыру үшін `lib/screens/orders_screen.dart:92` → `build` ішінде `context.watch<DeliveryBloc>()`
> "In `onPressed` I only send one event, I don't need to listen. `read` reads once. `watch` subscribes the widget to changes, so it belongs in `build` — in a callback it would throw an error."

### Q3 — `(json['price'] as num).toDouble()` құлауды қалай болдырмайды?
- **MoodCart:** `lib/models/product.dart:43`
- **MoodDrop:** `lib/models/product.dart:19`
> "JSON has one number type. The server can send `109` — an int — or `109.95` — a double. `as double` throws on an int. `num` is the parent of both, so the cast always works, and `.toDouble()` gives a double."

### Q4 — API сервистегі `try/catch`: Wi-Fi өшсе экранда не болады, Retry қалай қалпына келтіреді?
- **MoodCart:** `lib/services/product_api.dart:40` → `try`, `:56` → `on TimeoutException`, `:58` → `on http.ClientException` → `lib/screens/cloud_screen.dart:66` → `onRetry: load`, `:196` → «Retry Connection»
- **MoodDrop:** `lib/services/api_service.dart:56` → `try`, `:67` → `SocketException`, `:69` → `TimeoutException` → `lib/screens/orders_screen.dart:89` → `onRetry`
> "Without Wi-Fi the request throws. I catch it and turn it into a friendly message, so the screen shows an error view with a **Retry** button instead of crashing. Retry calls the same load function again: state goes back to Loading, and when the network is back — Success."

### Q5 — `main.dart`: тема мен кэш `runApp`-тан бұрын дискіден қалай жүктеледі?
- **MoodCart:** `lib/main.dart:26` → `ensureInitialized()`, `:27` → `SharedPreferences.getInstance()`, `:44` → `runApp`. Себет: `lib/providers/cart_provider.dart:30–33` → `getString` → `jsonDecode`
- **MoodDrop:** `lib/main.dart:25` → `ensureInitialized()`, `:27` → `StorageService.init()`, `:47` → `runApp`
> "`ensureInitialized` lets me use plugins before the app starts. I `await` SharedPreferences, so the theme and cart are already in memory when `runApp` builds the first frame — no white flash, nothing lost after a force-kill. Every change is saved right away with `jsonEncode`."

### Екі жоба туралы қосымша сұрақтар
- **How do the apps talk?**
  > "Firestore, both ways. MoodCart writes the order to `orders` (`lib/services/cloud_orders.dart`), MoodDrop listens with `snapshots()` (`lib/services/cloud_orders_listener.dart`). When the courier accepts or picks up, MoodDrop updates the `status` field of the same document, and MoodCart's tracker listens to it with `doc().snapshots()`."
- **What if Firebase is down?**
  > "`Firebase.initializeApp` is wrapped in `try/catch` + timeout in `main.dart`, so the app never crashes."
- **What if the customer has no internet at checkout?**
  > "Firestore keeps the write in a local queue. The sheet shows 'No internet — the order is saved and will be sent automatically' (`hasPendingWrites`), and the order reaches the courier as soon as the phone is online again."

---

## 5. Бірдеңе бұзылса

| Жағдай | Не істеймін |
|---|---|
| Телефон жоқ | Екеуі де эмуляторда: 6-қадамнан кейін MoodDrop-ты ашасыз, тапсырыс тізімнің басында «MoodCart» белгісімен тұрады |
| Интернет жоқ | MoodCart-та «No internet — the order is saved…» шығады. Интернет қосылғанда тапсырыс өзі кетеді. Cloud қате беті 4-қадамның өзі болады |
| Тапсырыс келмеді | Екі телефонда да интернетті тексеріңіз, MoodDrop-ты жауып, қайта ашыңыз |
| Эмулятор қатып қалды | Презентацияның 3-слайдындағы нақты скриншоттарды көрсетіңіз. Резервтегі слайдтар Thank you слайдынан кейін тұр |
| Жауабын білмейтін сұрақ | *"Let me open the file"* деп, жоғарыдағы кесте бойынша файлды ашыңыз |

---

## 6. Айыптардан сақтану

- **−30 (cold start-та құлау):** Firebase пен secure storage `try/catch` ішінде тұр. Демодан бұрын екі қосымшаны **толық жауып, бір рет ашып** тексеріп алыңыз.
- **−20 (бір файлдағы монолит):** `lib/` папкасы қабаттарға бөлінген, 3-бөлімде көрсетесіз.
- **0 (кодты түсіндіре алмау):** Q1–Q5-ті **дауыстап, файлды ашып** кемінде бір рет жаттықтырыңыз.

## Есте сақтайтын сандар
**2** қосымша · **~1 с** тапсырыс жету уақыты · **94** тест (69 + 25) · **0** overflow · **0** analyzer ескертуі · **#5, #15, #25** тегін
