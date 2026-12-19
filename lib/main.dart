import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'state/shopping_store.dart';
import 'ui/theme.dart';
import 'ui/screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = ShoppingStore(prefs)..load();
  runApp(BasketApp(store: store));
}

class BasketApp extends StatelessWidget {
  const BasketApp({super.key, required this.store});
  final ShoppingStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => MaterialApp(
          title: 'Basket',
          debugShowCheckedModeBanner: false,
          theme: basketTheme(Brightness.light),
          darkTheme: basketTheme(Brightness.dark),
          themeMode: store.themeMode,
          home: HomeScreen(store: store),
        ),
      );
}
