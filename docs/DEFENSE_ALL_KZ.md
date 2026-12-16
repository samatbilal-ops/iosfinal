# LW11 + LW12 + LW13: қорғау шпаргалкасы

## 0. Қорғауға дейін (5 минут)
```
cd C:\dev\solestore_lw12
findstr /s /i "path_provider" lib\*.dart     (ештеңе шықпауы керек)
flutter test                                  (бәрі өтуі керек)
```
Бір уақытта бір `flutter run` ғана жүргіз (тоқтату: `q`).

| Лаб | Іске қосу |
|---|---|
| LW11 | `flutter run -d chrome --web-port 5000` -> төменгі **Vault** табы |
| LW12 | `flutter run -d chrome -t lib/main_lw12.dart` |
| LW13 | `flutter run -d chrome -t lib/main_lw13.dart` (нағыз камера/GPS үшін телефон не эмулятор) |

---
## LW11: SharedPreferences + JSON (Vault)

**Демо (2 мин):** Dark mode қос -> атыңды жазып Save -> 2 жазба қос, біреуін белгіле -> `Ctrl+C`, Chrome-ды жап -> `flutter run -d chrome --web-port 5000` (порт бірдей!) -> бәрі орнында.

**Код көрсету:** `lib/main.dart` (preload), `lib/vault/services/vault_storage.dart`, `lib/vault/models/note_item.dart`.

**Сұрақтар**
- **`ensureInitialized()` не үшін?** `runApp()`-тан бұрын плагинді (SharedPreferences) шақыру үшін Flutter қозғалтқышы дайын болуы керек.
- **Тақырыпты неге `main()`-де оқимыз?** Бірінші кадр дұрыс тақырыппен салынады, ақ жыпылық болмайды.
- **`?? false`, `?? 'Guest User'` не үшін?** Алғашқы іске қосуда кілт жоқ, `get...` `null` қайтарады; `??` әдепкі мән береді.
- **`List<NoteItem>` қалай сақталады?** SharedPreferences тек `bool/int/double/String/List<String>` сақтайды, сондықтан `toJson()` -> `jsonEncode()` -> бір `String`; оқығанда `jsonDecode()` -> `fromJson()`.
- **SharedPreferences vs Keychain/KeyStore?** SharedPreferences деректі шифрламайды (Android: XML, iOS: plist), root/backup арқылы оқылады. Құпия дерек (токен, пароль) Keychain (iOS) / Keystore (Android) (`flutter_secure_storage`) арқылы.
- **Процесті өлтірсе дерек қайда?** Дискіде қалады; тек uninstall / Clear data өшіреді.

---
## LW12: BLoC / Cubit

**Демо (3 мин):** қате логин (`wrong@mail.kz` / `111111`) -> спиннер -> қызыл SnackBar. Demo account (`student@narxoz.kz` / `123456`) -> Catalog ("Hi, Student") -> бірнеше Add, Badge өседі -> Cart: өшіру, Total, Clear All -> Logout.

**Код көрсету:** `lib/lw12/auth/auth_cubit.dart`, `auth_state.dart`, `cart/cart_bloc.dart`, `screens/login_screen.dart` (`BlocConsumer`).

**Сұрақтар**
- **BlocListener vs BlocBuilder?** `BlocBuilder` күй өзгергенде виджетті қайта салады (ішінде SnackBar/навигация болмайды). `BlocListener` side-effect-ті (SnackBar, `Navigator`) бір рет орындайды, виджет қайтармайды. `BlocConsumer` екеуін біріктіреді.
- **Equatable рөлі?** `props` бойынша мәндер теңдігін береді. Bloc `emit` алдында жаңа күйді ескісімен `==` арқылы салыстырады: тең болса эмиссия болмайды, UI қайта салынбайды.
- **Cubit vs Bloc?** Cubit: әдіс шақырып, `emit` жасайды (event жоқ). Bloc: UI `add(Event)` жібереді, `on<Event>` өңдеуші күй шығарады.
- **Неге күй immutable?** Тізімді ішінен өзгертсек (`items.add`), Equatable ескі мен жаңаны бірдей санап UI жаңармайды; сондықтан әр өзгеріске жаңа `CartState`.
- **Badge екі экранда қалай синхронды?** `CartBloc` `MaterialApp`-тан жоғары бір рет жасалады; екі экран бір объектіні оқиды.
- **`read` vs `watch`/`BlocBuilder`?** `read` бір рет алады (event жіберуге), қайта салмайды. `watch`/`BlocBuilder` күйді тыңдап қайта салады.

---
## LW13: Camera, Gallery, GPS (Photo Diary)

**Демо (3 мин, ең жақсысы телефонда):** Take Photo -> камера рұқсаты (Allow) -> фото preview-да, GPS автоматты алынады (спиннер) -> Latitude/Longitude/Accuracy/Timestamp толады -> Pick Gallery -> Caption жазып SAVE -> тізімде thumbnail + координат + уақыт -> GPS өшіріп Fetch басу: "Turn on GPS" диалогы.

**Код көрсету:** `lib/lw13/services/location_service.dart`, `lib/lw13/screens/photo_diary_screen.dart` (`_pickPhoto`, `_ensureCameraPermission`), рұқсаттар: `AndroidManifest.xml`, `Info.plist`.

**Міндетті 2 сұрақ**
- **iOS-та `NSCameraUsageDescription` не үшін міндетті?** iOS камераға кірер алдында "не үшін" деген мәтінді талап етеді. `Info.plist`-те жоқ болса, қосымша камераға жүгінген сәтте жүйе оны жауып тастайды (crash), App Store-ға да қабылданбайды. Мәтін рұқсат диалогында көрсетіледі.
- **Android-та "Don't ask again" таңдалса?** Рұқсат тұрақты бас тартылады (permanently denied): `request()` диалог көрсетпей бірден `denied` қайтарады. Тек баптауларға жіберуге болады: `openAppSettings()`. Менде `isPermanentlyDenied` -> диалог + "Open settings"; геолокацияда `deniedForever` -> `Geolocator.openAppSettings()`.

**Қосымша**
- **Рұқсат пен қызмет айырмасы?** Рұқсат: қосымшаға GPS пайдалануға болады ма. Қызмет: құрылғыдағы GPS ауыстырғышы қосулы ма. Екеуі де керек: `isLocationServiceEnabled()` -> `checkPermission()` / `requestPermission()` -> `getCurrentPosition()`.
- **`imageQuality: 80`, `maxWidth: 1080` не үшін?** Камера фотосы бірнеше MB; ені 1080 px-ке дейін кішірейіп, JPEG 80% сығылады: жад пен диск үнемделеді.
- **`Image.file` vs `Image.network`?** `Image.file(File(path))` құрылғы файлдық жүйесінен оқиды, `Image.network` URL-ден жүктейді. Web-те файл жүйесі жоқ, сондықтан Web-те `Image.network`.
- **Accuracy ± 12.4 m не білдіреді?** Нақты орын көрсетілген нүктеден шамамен 12.4 м радиус ішінде.
- **Спиннер қалай?** `_fetchingGps = true` -> `setState` -> `CircularProgressIndicator`; `finally` ішінде `false`, қате болса да қалып қоймайды.
- **Қате болса қосымша неге құламайды?** Барлық GPS жолы `try/catch`-та; `LocationException` түрлері (`serviceDisabled`, `denied`, `deniedForever`, `unavailable`) бөлек өңделеді.

---
## Нұсқаушы "өзің жаздың ба?" десе
Файл құрылымын айт: LW11 `lib/vault`, LW12 `lib/lw12`, LW13 `lib/lw13`. Әрқайсысында model / service / screen бөлек. Бір функцияны (мысалы `AuthCubit.login` не `LocationService.currentPosition`) жолма-жол түсіндіре алатындай оқып шық.
