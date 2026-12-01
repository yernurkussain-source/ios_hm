# Финал қорғауы — MoodCart

## Демоға дейін (5 минут бұрын)

- Эмулятор / телефон қосулы, `flutter run` жасалған, интернет бар.
- Эмуляторда GPS: ⋯ → Location → `43.238949, 76.889709` → **Set location**.
- Себет пен coin бос болғаны жақсы (таза демо үшін қосымшаны бір рет жойып, қайта орнатуға болады).

## 3 минуттық сценарий

| Уақыт | Не көрсетемін | Не айтамын |
|---|---|---|
| 0:00 | Қосымша ашылады (splash → Login) | «MoodCart — көңіл-күйге қарай сатып алу қосымшасы. Иконка мен splash өзім жасаған.» |
| 0:15 | Қате құпиясөз → қызыл SnackBar, сосын `student@narxoz.kz / 123456` | «Кіру AuthCubit-пен: Loading → Error не Success. SnackBar `listener`-де, спиннер `builder`-де.» |
| 0:35 | Catalog: тізім ⇄ тор, тартып жаңарту, сырғытып өшіру → UNDO | «Lazy `ListView.separated` пен `GridView.builder`.» |
| 0:55 | Тауар қосу → AppBar белгішесі бірден өседі; себетте өшіру → каталог да жаңарады | «Бір CartBloc — барлық экран бірге жаңарады.» |
| 1:15 | Cloud табы: спиннер → тізім. Тауар → Hero, carousel, Share сілтемесі | «Нақты REST API, `fromJson` + `as num`. 3 күй.» |
| 1:40 | Ұшақ режимі → Cloud → қате беті → режимді өшіру → **Retry** | «Қосымша құламайды, қайта іске қоспай қалпына келеді.» |
| 2:00 | Profile → Dark mode қосу; Vault-та жазба қосу | «Тема `runApp`-тан бұрын жүктеледі — ақ жыпылықтау жоқ.» |
| 2:20 | **Қосымшаны толық жабу → қайта ашу** | «Кіру қажет емес (secure storage), себет, coin, тема, жазбалар орнында.» |
| 2:40 | `adb shell am start -d "narxoz://store/product/101"` (немесе Share сілтемесі) | «Deep link тауар бетін тікелей ашады.» |
| 2:55 | — | «Рахмет! 67 тест, 0 overflow, 15+ commit.» |

## Сұрақтар → кодтағы жауап

| Сұрақ | Жауап | Қай файл |
|---|---|---|
| `watch` пен `read` айырмасы? | `watch` — `build`-те, өзгерсе қайта салады. `read` — батырмада, бір рет оқиды. `select` — бір мәнге ғана жазылады. | `screens/cart_screen.dart`, `screens/catalog_screen.dart` (`BlocSelector`) |
| Экран B экран A белгішесін қалай жаңартады? | Екеуі де бір `CartBloc` тыңдайды; оқиға → жаңа `CartState` → `BlocBuilder` қайта салынады. | `blocs/cart_bloc.dart`, `screens/root_screen.dart` (Badge) |
| Неге `(json['price'] as num).toDouble()`? | API `109` (int) не `109.95` (double) береді; `as double` int-те құлайды. | `models/product.dart` → `fromJson` |
| 3 күй қалай бөлінген? | `products == null && loading` → спиннер; `products == null` → қате + Retry; әйтпесе тізім + RefreshIndicator. | `screens/cloud_screen.dart` |
| Тема неге жыпылықтамайды? | `ensureInitialized()` → `SharedPreferences.getInstance()` → `runApp`; бірінші кадр дұрыс тақырыппен. | `main.dart` |
| Себет қалай сақталады? | `toJson`/`jsonEncode` → `setString`; конструкторда `jsonDecode` → қайта жүктеледі. | `providers/cart_provider.dart` |
| BlocListener vs BlocBuilder? | Listener — бір реттік әрекет (SnackBar, навигация); Builder — виджет салады. | `screens/login_screen.dart` (`BlocConsumer`) |
| Equatable не үшін? | Күйлер мәні бойынша салыстырылады → бірдей күй қайта салынбайды. | `blocs/auth_state.dart` |
| SharedPreferences vs Keychain? | SharedPreferences шифрланбайды; сессия `flutter_secure_storage` → Keychain/KeyStore. | `services/session_store.dart` |
| Құпиясөз қалай сақталады? | Тек salt + PBKDF2 хеші; SQL параметрмен. | `services/user_repository.dart` |
| Overflow жоқ екенін қалай білесің? | Тест барлық экранды 320, 430, 1024 ендерде ашады, overflow болса құлайды. | `test/responsive_test.dart` |
| Неге `const`? | Виджет бір рет құрылады, қайта салынғанда қайта жасалмайды → жылдамырақ. Lint `prefer_const_constructors` қосулы. | `analysis_options.yaml` |
| «Don't ask again» (Android)? | Рұқсат біржола жабылады → «SETTINGS» батырмасы `openAppSettings()`. | `screens/photo_diary_screen.dart` |
