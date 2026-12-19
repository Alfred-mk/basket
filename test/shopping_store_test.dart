import 'package:basket/models/shopping.dart';
import 'package:basket/state/shopping_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('round-trips local lists and settings and supports completion', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ShoppingStore(prefs)..load();
    final list = ShoppingList(name: 'A list', budget: 500);
    store.addList(list);
    final item = ShoppingItem(name: 'Milk', actualPrice: 120);
    store.addItems(list, [item]);
    store.toggleItem(list, item);
    store.complete(list);
    store.setTheme(ThemeMode.dark);
    await store.flush();
    final restored = ShoppingStore(prefs)..load();
    expect(restored.active, isEmpty);
    expect(restored.history.single.spent, 120);
    expect(restored.themeMode, ThemeMode.dark);
    restored.reopen(restored.history.single);
    await restored.flush();
    expect(restored.active.single.name, 'A list');
  });
  test('preserves malformed persisted data rather than overwriting it', () async {
    SharedPreferences.setMockInitialValues({ShoppingStore.storageKey: 'invalid json'});
    final prefs = await SharedPreferences.getInstance();
    final store = ShoppingStore(prefs)..load();
    expect(store.storageError, isNotNull);
    store.addList(ShoppingList(name: 'temporary'));
    await store.flush();
    expect(prefs.getString(ShoppingStore.storageKey), 'invalid json');
  });
}
