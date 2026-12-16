# Final Project: қорғау шпаргалкасы (100 ұпай)

> Емтихан құжатының 5 үлгі сұрағы мен кодтағы жауаптары: `docs/EXAM_5Q_KZ_RU.md`.

## 0. Қорғау алдында (5 минут)
```
powershell -ExecutionPolicy Bypass -File .\scripts\preflight.ps1
```
Бұл құрылым, коммит саны, скриншоттар, `flutter analyze` және `flutter test` тексереді.

```
cd C:\dev\solestore_lw12
flutter test                          (бәрі өтуі керек)
flutter run -d chrome --web-port 5000
```
- **Overflow тексеру:** Chrome терезесін өте тар (~320 px) және кең етіп созып көр. Қызыл/сары жолақ шықпауы керек.
- **Kill-app тексеру:** себетке 2 өнім қос, 1 favorite белгіле, Vault-та Dark mode қос -> терминалда `q` -> қайта `flutter run -d chrome --web-port 5000` (порт бірдей) -> Registration арқылы өт -> себет, favorite, қараңғы тақырып орнында.
- Интернетті өшіріп Cloud табын ашып Error + Retry көрсетуге болады.

## 1. 3 минуттық демо (5 ұпай)

| Уақыт | Не көрсетемін | Рубрика |
|---|---|---|
| 0:00 | "SoleStore: аяқ киім дүкені, LW5-LW13 бір жобаға жиналған" | Архитектура |
| 0:20 | Registration -> Feed: list/grid, pull-to-refresh, swipe-delete + UNDO | UI/UX |
| 0:50 | Өнімді аш: **Hero** ұшуы, **PageView** карусель, Add to Cart. AppBar **badge** өседі | UI, State |
| 1:20 | **Cloud** табы: spinner -> тізім; іздеу (debounce); Add to Cart -> badge бірден жаңарады | Network, State |
| 1:50 | Cart: +/-, өшіру, UNDO, Total | State |
| 2:10 | Favorites, Vault: Dark mode қос | Storage |
| 2:30 | **Kill & Restart:** жап, қайта аш: себет + favorite + тақырып қалды | Storage (4 ұпай) |
| 2:50 | Profile: LW12 BLoC shop, LW13 diary, deep link (`narxoz://store/product/3`) | Bonus |

## 2. Рубрика бойынша қайда не бар

| Талап | Код |
|---|---|
| Папкалар models/providers/screens/widgets | `lib/models`, `lib/providers`, `lib/screens`, `lib/widgets` |
| Provider ChangeNotifier | `lib/providers/cart_provider.dart`, `favorites_provider.dart` |
| Көп экран синхроны | `lib/widgets/cart_badge_button.dart` (`context.select`) |
| `watch` build-те, `read` click-те | `root_screen.dart` (`watch` + `read` `_openDetail`), `detail_screen.dart` |
| REST API | `lib/explorer/services/product_api.dart` (fakestoreapi.com) |
| Type-safe `fromJson` | `lib/explorer/models/product.dart` (`as num?)?.toDouble()`) |
| 3 UI күй + Retry | `lib/explorer/screens/explorer_screen.dart`, `widgets/error_view.dart` |
| Hero / PageView / Pull-to-refresh | `product_row.dart`, `photo_carousel.dart`, `explorer_screen.dart` (`RefreshIndicator`) |
| Theme pre-load | `lib/main.dart` (`ensureInitialized` + `getInstance` `runApp` алдында) |
| Cart/favorites кэші | `lib/services/cart_storage.dart`, `favorites_storage.dart` (`jsonEncode`) |
| Bonus: debounce | `lib/utils/debouncer.dart` + `explorer_screen.dart` |
| Bonus: deep link | `lib/utils/deep_link.dart`, `main.dart` (`onGenerateRoute`), `explorer/screens/deep_link_product_screen.dart` |
| Bonus: icon + splash | `assets/branding`, `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` |

## 3. Ықтимал сұрақтар (қысқа жауаптар)

**`context.watch` пен `context.read` айырмасы?**
`watch` `build` ішінде: провайдер өзгергенде виджет қайта салынады. `read` оқиға өңдеушіде (`onPressed`): бір рет алады, қайта салмайды. `build` ішінде `read` қолдансам UI жаңармайды, ал `onPressed` ішінде `watch` қолдансам қате болады. `select` тек бір мәнді (badge саны) тыңдап, артық қайта салуды азайтады.

**Badge барлық экранда қалай синхронды?**
`CartProvider` `MaterialApp`-тан жоғары бір рет жасалады. Барлық экран бір объектіні оқиды. Өзгерген сайын `notifyListeners()` оны тыңдайтын виджеттерді қайта салады.

**`json['price'] as num).toDouble()` не үшін?**
JSON-да `10` int, `10.5` double болып келеді. `as double` тікелей жазсам `10`-да қате (crash) шығады. `num` екеуін де қабылдайды, `.toDouble()` біркелкі түрге айналдырады. Қосымша `?? 0.0` өріс жоқ болғанда құлатпайды.

**Үш UI күйін қалай жасадың?**
`enum _LoadState { loading, success, error }`. `_load()` күйді `loading` етіп, `fetchProducts()` күтеді, содан кейін `success` не `error`. `build` ішінде `switch` күйге қарай spinner, тізім не `ErrorView` + **Retry** (`onRetry: _load`) көрсетеді.

**Қате түрлерін қалай ажыраттың?**
`ProductApi` барлық жағдайды (200, 404, 5xx, timeout, интернет жоқ, бұзық JSON) бір `ApiException`-ға айналдырады: UI тек `message` пен `isOffline` біледі.

**Theme неге `main()`-де оқылады?**
`runApp()`-тан бұрын `await SharedPreferences.getInstance()` жасасам, бірінші кадр дұрыс тақырыппен салынады, ақ жыпылық болмайды. `ensureInitialized()` плагин шақыру үшін қозғалтқыш дайын болуы керек.

**Себет дискіге қалай сақталады?**
`CartProvider` әр өзгерістен кейін `_commit()` шақырады: тізімді `jsonEncode(items.map(toJson))` арқылы бір `String` етіп `SharedPreferences`-ке жазады, содан кейін `notifyListeners()`. Іске қосқанда конструктор `CartStorage.load()` арқылы қалпына келтіреді. Бұзылған JSON болса, бос себет (crash жоқ).

**Debounce не үшін?**
Іздеу өрісінде әр әріпке `setState` жасамау үшін: `Debouncer` әр жаңа әріпте таймерді тастап, пайдаланушы 400 мс тоқтағанда ғана бір рет сүзеді. Бұл қайта салу санын азайтады.

**Deep link қалай жұмыс істейді?**
Android `AndroidManifest.xml`-дегі `intent-filter` (`narxoz://store`) сілтемені қосымшаға бағыттайды. Flutter оны `/product/3` route атына айналдырады, `onGenerateRoute` `parseProductId` арқылы id алып, `DeepLinkProductScreen` ашады, ол бір өнімді API-дан жүктеп (`fetchProduct`) көрсетеді. Web-те `localhost:5000/#/product/3` дәл солай. Профильде тексеру құралы бар.

**Hero анимациясы қалай жұмыс істейді?**
Тізімдегі суретті де, детальдағы суретті де бірдей `tag`-пен `Hero` ішіне саламын. Navigator route ауысқанда Flutter суретті бір орыннан екіншісіне "ұшырады".

**Provider мен BLoC айырмасы?**
Provider: класс күйді сақтап, `notifyListeners()` шақырады: қарапайым, аз код. BLoC: UI event жібереді, `on<Event>` өңдеуші жаңа immutable күй шығарады: күй ағыны бақыланады, тестілеуге ыңғайлы. Дүкен үшін Provider, LW12-де BLoC көрсеттім.

**Неге `IndexedStack`?**
Табтарды ауыстырғанда әр таб күйін (скролл, тізім) сақтайды, қайта салынбайды.

## 4. Бонус туралы адал жауап
`flutter_secure_storage` (+3) қосқан жоқпын: ол Windows-та `path_provider` -> `objective_c` тізбегін қайта әкеліп, құрастыруды бұзуы мүмкін (пайдаланушы атындағы бос орын). Қауіпсіз сақтау үшін Keychain/Keystore идеясын түсіндіре аламын: SharedPreferences шифрланбаған, токен/парольді `flutter_secure_storage` сақтайды (iOS Keychain, Android Keystore).

## 5. GitHub
```
cd C:\dev\solestore_lw12
powershell -ExecutionPolicy Bypass -File .\scripts\git_commit_plan.ps1
git remote add origin <сілтеме>
git push -u origin main
```
(`<сілтеме>` орнына нақты репозиторий URL-ін жаз.) Репозиторий **public** болуы керек, 10+ коммит көрінеді.

## 6. Питч (RU, 1 минута)
> "SoleStore - мобильный магазин кроссовок для студентов Нархоз. Пользователь видит локальный каталог и онлайн-каталог из REST API, добавляет товары в избранное и корзину. Корзина, избранное и тема сохраняются на диск и восстанавливаются после перезапуска. Если нет интернета, показывается экран ошибки с кнопкой Retry. Состояние общее для всех экранов: значок корзины обновляется мгновенно."
