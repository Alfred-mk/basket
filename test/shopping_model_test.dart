import 'package:basket/models/shopping.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('estimates, checked items and actual paid prices remain distinct', () {
    final list = ShoppingList(name: 'Groceries', budget: 1000, items: [
      ShoppingItem(name: 'Rice', estimatedPrice: 400, actualPrice: 450, purchased: true),
      ShoppingItem(name: 'Eggs', estimatedPrice: 300, purchased: true),
      ShoppingItem(name: 'Bread', actualPrice: 100),
    ]);
    expect(list.spent, 450);
    expect(list.estimatedTotal, 700);
    expect(list.remainingBudget, 550);
    expect(list.unpricedPurchasedCount, 1);
    expect(list.purchasedCount, 2);
    expect(list.remainingCount, 1);
    expect(list.progress, closeTo(2 / 3, .0001));
  });
  test('budget is optional, and overspending is represented', () {
    final item = ShoppingItem(name: 'Rice', actualPrice: 200, purchased: true);
    expect(ShoppingList(name: 'No budget', items: [item]).remainingBudget, isNull);
    expect(ShoppingList(name: 'Budget', budget: 100, items: [item]).remainingBudget, -100);
  });
  test('duplicating resets purchase state and actual prices', () {
    final original = ShoppingList(name: 'Test', budget: 300, items: [
      ShoppingItem(name: 'Milk', purchased: true, actualPrice: 100, estimatedPrice: 90),
      ShoppingItem(name: 'Bread', estimatedPrice: 80),
    ], completedAt: DateTime(2026, 12, 19));
    final copy = original.duplicate();
    expect(copy.id, isNot(original.id));
    expect(copy.items.first.id, isNot(original.items.first.id));
    expect(copy.items.first.purchased, false);
    expect(copy.items.first.actualPrice, isNull);
    expect(copy.items.first.estimatedPrice, 90);
    expect(copy.isComplete, false);
    expect(copy.budget, 300);
    final remainder = original.duplicate(remainingOnly: true);
    expect(remainder.items.single.name, 'Bread');
    expect(remainder.budget, isNull);
  });
  test('serialization preserves optional fields and free actual purchases', () {
    final list = ShoppingList(name: 'Household', category: ListCategory.household, items: [
      ShoppingItem(name: 'Free sample', purchased: true, actualPrice: 0, notes: 'Promo'),
    ]);
    final restored = ShoppingList.fromJson(list.toJson());
    expect(restored.id, list.id);
    expect(restored.budget, isNull);
    expect(restored.items.single.notes, 'Promo');
    expect(restored.unpricedPurchasedCount, 0);
    expect(restored.category, ListCategory.household);
  });
  test('currency formatting', () {
    expect(money(1250, 'KSh'), 'KSh 1,250');
    expect(money(-250.5, 'USD'), '−USD 250.50');
  });
}
