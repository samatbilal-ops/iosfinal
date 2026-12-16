# Емтихан үлгі сұрақтары (5 сұрақ): кодтағы жауаптар

Емтиханда оқытушы 2 сұрақ таңдап, **өз кодыңнан** көрсетуді сұрайды. Төменде әр сұрақ үшін:
қай файлды ашу керек, не көрсету керек, қысқа жауап (KZ) және орысша бір сөйлем (RU).

---
## 1. `notifyListeners()` / `emit(...)`: неге тізімді орнында өзгертпейміз?

**Қайда:**
- Provider: `lib/providers/cart_provider.dart` -> `_commit()` (ішінде `notifyListeners()`), `items` getter.
- BLoC: `lib/lw12/cart/cart_bloc.dart` -> `_onAdd` (соңында `emit(CartState.fromItems(next))`).

**Жауап (KZ):** BLoC/Cubit `emit` алдында жаңа күйді ескісімен `==` арқылы салыстырады. Егер ескі тізімді орнында өзгертсем (`state.items.add(x)`), жаңа және ескі күй **бір объект**, сондықтан `==` "өзгеріс жоқ" дейді, UI жаңармайды. `_onAdd`-та мен әрқашан **жаңа тізім** жасаймын (`[...state.items, CartLine(...)]`) және `Equatable` жаңа мәнді анықтайды. Provider-де де `items` getter әр жолы жаңа `List.unmodifiable` береді, ал `context.select` ескі мен жаңа мәнді салыстыратындықтан, сыртқа берілген тізімді тікелей өзгертуге болмайды.

**RU:** В BLoC `emit` сравнивает новое состояние со старым через `==`; если мутировать список на месте, старое и новое состояние - один и тот же объект, поэтому UI не обновится. Поэтому я каждый раз создаю новый список.

---
## 2. `onPressed`-те `context.read`, ал `build()`-те `context.watch`: неге?

**Қайда:** `lib/widgets/cart_toggle_button.dart`
```dart
final inCart = context.select<CartProvider, bool>((cart) => cart.contains(product.id)); // build ішінде
void onPressed() => context.read<CartProvider>().toggle(product);                        // басқанда
```
Тағы: `lib/screens/cart_screen.dart` -> `build` ішінде `context.watch<CartProvider>()`.

**Жауап (KZ):** `watch` (және `select`) виджетті провайдерге **жазылдырады**: деректер өзгергенде `build` қайта шақырылады, сондықтан ол тек `build` ішінде қолданылады. `read` провайдерді **бір рет алады**, жазылмайды, сондықтан оқиға өңдеушіде (`onPressed`) қолданылады: әрекет жасау үшін қайта салу керек емес. `onPressed` ішінде `watch` қолдансам Flutter қате береді, ал `build` ішінде `read` қолдансам UI жаңармайды. `select` тек бір мәнді (`inCart`) тыңдап, артық қайта салуды азайтады.

**RU:** `watch` подписывает виджет и нужен в `build`; `read` берёт объект один раз и используется в обработчиках нажатий, где перерисовка не нужна.

---
## 3. `fromJson`: `(json['price'] as num).toDouble()` не үшін?

**Қайда:** `lib/explorer/models/product.dart` -> `factory Product.fromJson`
```dart
price: json['price'] is num ? (json['price'] as num).toDouble() : 0.0,
```

**Жауап (KZ):** JSON-да сан `10` (int) не `10.5` (double) болып келеді, ал Dart-та `int` мен `double` әртүрлі типтер. `json['price'] as double` деп жазсам, сервер `10` жіберген сәтте `type 'int' is not a subtype of type 'double'` қатесі шығып, қосымша құлайды. `num` екеуінің ортақ атасы, сондықтан екеуін де қабылдайды, ал `.toDouble()` біркелкі `double` етеді. `json['price'] is num ? ... : 0.0` тексеруі өріс жоқ, `null` не қате типті (мысалы `"free"` жолы) болғанда да құламай, әдепкі мәнге түсуін қамтамасыз етеді.

**RU:** `num` принимает и int, и double; `.toDouble()` приводит к double. Без этого при целом числе от сервера будет TypeError и приложение упадёт.

---
## 4. `try/catch` желі сервисінде: интернет жоқ (`SocketException`) және Retry

**Қайда:**
- `lib/explorer/services/product_api.dart` -> `_get<T>()`: `on SocketException`, `on http.ClientException`, `on TimeoutException`, `on FormatException`.
- `lib/explorer/screens/explorer_screen.dart` -> `_load()` және `ErrorView(onRetry: _load)`.

**Жауап (KZ):** `_get` барлық қатені бір `ApiException`-ға айналдырады: `SocketException` (Wi-Fi/интернет жоқ) не `ClientException` -> `isOffline: true`, `TimeoutException` -> 10 секундтан кейін, 404/5xx -> статус кодымен, бұзық JSON (`FormatException`) -> "unexpected format". `ExplorerScreen._load()` күйді `loading` етіп, сұрау жібереді, `ApiException` ұстап `error` күйіне өтеді, ал `ErrorView` **Retry** түймесі `onRetry: _load` арқылы сол `_load()` әдісін қайта шақырады: яғни spinner шығып, сұрау қайта жіберіледі.

**RU:** Сервис превращает любую ошибку в `ApiException` (SocketException/ClientException -> offline). Экран ловит её, показывает ErrorView, а кнопка Retry снова вызывает `_load()`.

---
## 5. `main.dart`: тақырып пен кэш диктен қалай жүктеледі?

**Қайда:** `lib/main.dart`
```dart
WidgetsFlutterBinding.ensureInitialized();
final prefs = await SharedPreferences.getInstance();      // runApp() алдында
...
CartProvider(storage: CartStorage(prefs)),                // себет қалпына келеді
FavoritesProvider(storage: FavoritesStorage(prefs)),      // favorites қалпына келеді
ThemeController(storage)                                  // тақырып бірінші кадрдан бұрын белгілі
```
Қалпына келтіру: `lib/services/cart_storage.dart` -> `load()` (`jsonDecode`), сақтау: `save()` (`jsonEncode`).

**Жауап (KZ):** `main()` `async` және `runApp()`-тан бұрын `await SharedPreferences.getInstance()` жасайды. `ensureInitialized()` плагин шақыру үшін қозғалтқыш дайын болуы керек. Содан кейін алынған `prefs` арқылы тақырып, себет, favorites провайдерлерінің бастапқы мәні диктен оқылады, сондықтан бірінші кадр дұрыс тақырыппен салынады (ақ жыпылық жоқ), ал "Kill & Restart"-тан кейін деректер орнында болады.

**RU:** До `runApp()` я ждём `SharedPreferences.getInstance()` и передаю prefs в провайдеры: тема, корзина и избранное читаются с диска до первого кадра.

---
## Қосымша сұрақтар (кездесуі мүмкін)

- **Неге `IndexedStack`?** Табтар ауысқанда әр таб күйін (скролл, тізім) сақтайды.
- **Provider мен BLoC айырмасы?** Provider: класс күйді сақтап `notifyListeners()` шақырады. BLoC: UI event жібереді, `on<Event>` жаңа immutable күй `emit` етеді.
- **Hero қалай?** Екі экранда да сурет бірдей `tag`-пен `Hero` ішінде, Navigator ауысқанда Flutter оны "ұшырады".
- **Debounce?** `lib/utils/debouncer.dart`: әр әріпте таймер тасталады, 400 мс тоқтағанда ғана сүзгі орындалады.
- **Deep link?** `lib/utils/deep_link.dart` + `main.dart` -> `onGenerateRoute` -> `DeepLinkProductScreen`.
- **Неге дерекқор емес, JSON?** Кэш шағын (себет, favorites). Көлем өссе, SQLite/Hive-ке көшемін, себебі SharedPreferences бәрін жадқа жүктейді, сұраныс/индекс жоқ.
