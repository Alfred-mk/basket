import 'package:basket/services/text_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts quantity, item name and optional price from common text', () {
    final items = parseShoppingText('Shopping list:\n- 2kg rice\n• Bread x2\n3. Eggs - 1 tray\nSugar 2kg - KSh 1,350\nTomatoes');
    expect(items.length, 5);
    expect(items[0].name, 'rice');
    expect(items[0].quantity, '2 kg');
    expect(items[1].name, 'Bread');
    expect(items[1].quantity, '2');
    expect(items[2].name, 'Eggs');
    expect(items[2].quantity, '1 tray');
    expect(items[3].name, 'Sugar');
    expect(items[3].quantity, '2 kg');
    expect(items[3].estimatedPrice, 1350);
    expect(items.last.estimatedPrice, isNull);
  });
  test('recognizes comma and semicolon separated items', () {
    final items = parseShoppingText('milk, bread; tomatoes\r\n[ ] eggs');
    expect(items.map((i) => i.name), ['milk', 'bread', 'tomatoes', 'eggs']);
  });
  test('preserves duplicate entries for selection in review', () {
    expect(parseShoppingText('milk\nMilk').length, 2);
    expect(parseShoppingText('   \n ; ').isEmpty, true);
  });
}
