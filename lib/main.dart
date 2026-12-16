import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'explorer/screens/deep_link_product_screen.dart';
import 'lw12/auth/auth_cubit.dart';
import 'lw12/cart/cart_bloc.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/registration_screen.dart';
import 'services/cart_storage.dart';
import 'services/favorites_storage.dart';
import 'utils/deep_link.dart';
import 'vault/providers/theme_controller.dart';
import 'vault/services/vault_storage.dart';

Future<void> main() async {
  // Flutter engine must be ready before using plugins (SharedPreferences)
  // and BEFORE runApp(), so the saved theme, cart and favorites are known at
  // the very first frame -> no white flash when the app opens in dark mode.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = VaultStorage(prefs);

  runApp(
    MultiProvider(
      providers: [
        // One CartProvider for the whole app, restored from disk.
        ChangeNotifierProvider(
          create: (_) => CartProvider(storage: CartStorage(prefs)),
        ),
        // Favorites: global store, restored from disk.
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(storage: FavoritesStorage(prefs)),
        ),
        // Local storage + theme (pre-loaded above).
        Provider<VaultStorage>.value(value: storage),
        ChangeNotifierProvider(create: (_) => ThemeController(storage)),
        // BLoC / Cubit (opened from Profile -> "LW12").
        BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
      ],
      child: const MyApp(),
    ),
  );
}

/// On the web/desktop the mouse can drag lists too -> pull-to-refresh works in Chrome.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoleStore',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepOrange),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
      ),
      // Persisted Dark Mode switch.
      themeMode: context.watch<ThemeController>().mode,
      // Flow: Registration -> Root with tabs -> Detail
      home: const RegistrationScreen(),
      // Deep links: narxoz://store/product/12 -> route "/product/12"
      // (also http://localhost:5000/#/product/12 in Chrome).
      onGenerateRoute: (settings) {
        final id = parseProductId(settings.name ?? '');
        if (id == null) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DeepLinkProductScreen(productId: id),
        );
      },
      // Any other unknown route falls back to the start screen (no crash).
      onUnknownRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => const RegistrationScreen(),
      ),
    );
  }
}
