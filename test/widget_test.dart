import 'package:basket/main.dart';
import 'package:basket/models/shopping.dart';
import 'package:basket/state/shopping_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('starts without an account and can create a list', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ShoppingStore(prefs)..load();
    await tester.pumpWidget(BasketApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('My shopping lists'), findsOneWidget);
    await tester.tap(find.text('Create shopping list'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Weekend groceries');
    await tester.ensureVisible(find.text('Create list'));
    await tester.tap(find.text('Create list'));
    await tester.pumpAndSettle();
    expect(store.active.single.name, 'Weekend groceries');
    expect(store.active.single.budget, isNull);
    expect(find.text('Weekend groceries'), findsOneWidget);
    await store.flush();
  });

  testWidgets('a checked item updates progress and remains unpriced', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ShoppingStore(prefs)..load();
    final list = ShoppingList(name: 'Weekend trip', items: [ShoppingItem(name: 'Milk')]);
    store.addList(list);
    await tester.pumpWidget(BasketApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekend trip'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(list.purchasedCount, 1);
    expect(list.unpricedPurchasedCount, 1);
    expect(find.text('Complete shopping'), findsOneWidget);
    await store.flush();
  });
}
