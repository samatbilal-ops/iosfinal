# SoleStore - Narxoz Mobile Store (Flutter)

A sneaker store app that grew lab by lab (LW5-LW13) into one project:
registration, local catalog, cloud REST catalog, global state (Provider **and** BLoC),
offline persistence, camera + GPS photo diary and deep links.

| | |
|---|---|
| Framework | Flutter 3 / Dart 3, Material 3, light + dark theme |
| State | `provider` (ChangeNotifier) for the store, `flutter_bloc` / `equatable` for the BLoC shop |
| Network | `http` -> https://fakestoreapi.com/products |
| Storage | `shared_preferences` (theme, cart, favorites, notes, diary as JSON) |
| Hardware | `image_picker`, `geolocator`, `permission_handler` |

## Screenshots

| | | |
|---|---|---|
| ![Registration](docs/screenshots/01_registration.png) | ![Feed](docs/screenshots/02_feed.png) | ![Detail](docs/screenshots/03_detail_hero_carousel.png) |
| Registration | Feed (list / grid) | Detail: Hero + PageView carousel |
| ![Cloud](docs/screenshots/04_cloud_success.png) | ![Error](docs/screenshots/05_cloud_error_retry.png) | ![Cart](docs/screenshots/06_cart.png) |
| Cloud catalog (REST API) | Error + Retry | Cart (global state, persisted) |
| ![Favorites](docs/screenshots/07_favorites.png) | ![Dark](docs/screenshots/08_vault_dark.png) | ![BLoC](docs/screenshots/09_lw12_bloc.png) |
| Favorites | Vault, dark mode | LW12 BLoC shop |
| ![Diary](docs/screenshots/10_lw13_photo_diary.png) | | |
| LW13 photo diary | | |

## Dependencies

| Package | Used for |
|---|---|
| `provider` | global state: `CartProvider`, `FavoritesProvider`, theme |
| `flutter_bloc`, `equatable` | LW12: `AuthCubit`, `CartBloc`, immutable states |
| `http` | REST API requests (`ProductApi`) |
| `shared_preferences` | offline cache: theme, cart, favorites, notes, diary (JSON) |
| `image_picker` | camera and gallery (LW13) |
| `geolocator` | GPS coordinates (LW13) |
| `permission_handler` | runtime camera permission (LW13) |
| `flutter_launcher_icons`, `flutter_native_splash` (dev) | app icon and splash screen |
| `flutter_test` (dev) | unit tests |

## App flow

```
Registration -> Root (bottom tabs)
                 |- Feed       sneaker catalog: list/grid, pull-to-refresh, swipe-to-delete + UNDO
                 |- Cloud      products from the REST API, search (debounced), categories
                 |- Favorites  saved sneakers (persisted)
                 |- Profile    settings, deep link tester, LW12 BLoC shop, LW13 photo diary
                 '- Vault      dark mode, username, JSON notes (persisted)
Detail screens: Hero image, PageView photo carousel, share sheet, Add to Cart
Cart (global, persisted): quantity +/-, UNDO, total
```

## Architecture

```
lib/
  models/       Product, CartItem  (+ toJson / fromJson)
  providers/    CartProvider, FavoritesProvider   <- global ChangeNotifier stores
  services/     CartStorage, FavoritesStorage     <- SharedPreferences + jsonEncode
  screens/      registration, root, feed, favorites, profile, detail, cart
  widgets/      reusable UI (cards, tiles, badge, chips, empty states)
  utils/        Debouncer, deep link parser
  data/         local sneaker catalog
  explorer/     cloud catalog: models / services (ProductApi) / screens / widgets
  vault/        LW11: theme controller, storage, notes screen
  lw12/         LW12: auth Cubit + cart Bloc (auth/, cart/, screens/, widgets/)
  lw13/         LW13: photo diary (models/, services/, screens/, widgets/)
  main.dart     entry point: pre-loads storage BEFORE runApp()
assets/branding/   app icon + splash logo
docs/              defense notes (Q&A) and setup guides
scripts/           PowerShell helpers: installer, permissions, deep link, git commits
test/              unit tests
```

Rule: **models** hold data, **providers/blocs** hold state, **services** talk to disk/network,
**screens/widgets** only draw and send events.

## Features

### Global state
- `CartProvider` and `FavoritesProvider` are created once above `MaterialApp` (`MultiProvider`).
- Every screen shares them: adding to the cart on the Cloud tab updates the AppBar badge on every screen instantly.
- `context.watch` / `context.select` inside `build`, `context.read` inside click handlers.
- LW12 repeats the idea with BLoC: `AuthCubit` (Equatable states, `BlocConsumer`) and an event-driven `CartBloc`.

### Networking (`lib/explorer`)
- `ProductApi.fetchProducts()` and `fetchProduct(id)`: `http.get` + 10 s timeout, handles 200 / 404 / 5xx / offline / broken JSON -> one `ApiException`.
- `Product.fromJson` is type-safe: `(json['price'] as num?)?.toDouble() ?? 0.0`, every field has a fallback.
- Three UI states: spinner -> product feed -> error view with **Retry Connection**; pull-to-refresh keeps old data if refresh fails.

### Offline persistence
- `main()` calls `WidgetsFlutterBinding.ensureInitialized()` and `await SharedPreferences.getInstance()` **before** `runApp()`:
  theme, cart and favorites are known at the first frame (no white flash in dark mode).
- Cart, favorites, notes and photo diary are saved as JSON after every change and restored on start.
- **Kill-app test:** add items to the cart, mark favorites, switch to dark mode, force-quit, reopen: everything is back.

### UI / UX
- 3+ connected screens with `Navigator`, Hero animation (list -> detail), `PageView` photo carousel, `RefreshIndicator`.
- Centered, `ConstrainedBox`-limited layouts, no fixed heights on text: no RenderFlex overflow on small screens.

### Extras (bonus)
- Debounced search on the Cloud tab (`Debouncer`, 400 ms).
- Deep link `narxoz://store/product/<id>` (Android intent-filter, iOS URL scheme, Web `#/product/<id>`, in-app tester in Profile).
- Custom launcher icon and native splash screen (`flutter_launcher_icons`, `flutter_native_splash`).

## Run

```
flutter pub get
flutter run -d chrome --web-port 5000                 # the whole app
flutter run -d chrome -t lib/main_lw12.dart           # LW12 BLoC shop
flutter run -d chrome -t lib/main_lw13.dart           # LW13 photo diary (best on a real phone)
flutter test
```

Deep link on an Android device/emulator:
```
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"
```

Native setup (permissions, deep link, icon, splash) is automated by `scripts/install_into_project.ps1`.

## Tests

`flutter test` runs unit tests for: cart / favorites persistence, JSON parsing, REST API
(mocked HTTP: 200, 404, 5xx, offline, timeout, broken JSON), deep link parser, debouncer,
AuthCubit and CartBloc state sequences, diary storage and formatters.

## Requirements coverage

| Requirement | Where |
|---|---|
| Feed screen: Column, Row, Card | `lib/screens/feed_tab.dart`, `lib/widgets/catalog_list_item.dart`, `catalog_grid_card.dart` |
| Detail screen: Stack overlay banner, Tags, responsive layout | `lib/screens/detail_screen.dart` (`Stack`, `Chip`, `Wrap`, `LayoutBuilder`) |
| StatefulWidget + `setState` | favorite button and size picker (detail), list/grid + sort (feed), registration form |
| Folder architecture | `lib/models`, `providers`, `services`, `screens`, `widgets`, `utils` |
| Global state | `CartProvider`, `FavoritesProvider`, LW12 `AuthCubit` / `CartBloc` |
| REST API + 3 UI states + Retry | `lib/explorer` |
| Offline persistence | theme pre-load, cart, favorites, notes, diary (JSON) |
| Bonus | debounced search, deep link, launcher icon + splash |

## Labs inside the project

| Lab | Topic | Where |
|---|---|---|
| 5-9 | UI, navigation, catalog, global cart | `lib/screens`, `lib/widgets`, `lib/providers` |
| 10 | Cloud REST explorer, Hero, carousel, share | `lib/explorer` |
| 11 | SharedPreferences, theme pre-load, JSON notes | `lib/vault` |
| 12 | BLoC / Cubit | `lib/lw12` |
| 13 | Camera, gallery, GPS | `lib/lw13` |
