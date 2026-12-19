import '../models/shopping.dart';

/// Local, deterministic parsing. Ambiguous phrases are left for review.
List<ShoppingItem> parseShoppingText(String input) {
  final lines = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split(RegExp(r'[\n;]|,(?!\d{3}(?:\D|$))'));
  final result = <ShoppingItem>[];
  for (var line in lines) {
    line = line.trim().replaceFirst(RegExp(r'^(?:[-*•–—]\s*|\d+[.)]\s+|\[[ xX]\]\s*)+'), '').trim();
    if (line.isEmpty) continue;
    if (RegExp(r'^(?:shopping list|groceries|shopping):?$', caseSensitive: false).hasMatch(line)) continue;
    double? price;
    final priceMatch = RegExp(r'\s*(?:[-–—:]\s*)?(?:KShs?|KES|USD|EUR|GBP|\$|€|£)\s*([\d,]+(?:\.\d{1,2})?)\s*$', caseSensitive: false).firstMatch(line);
    if (priceMatch != null) {
      price = double.tryParse(priceMatch.group(1)!.replaceAll(',', ''));
      line = line.substring(0, priceMatch.start).trim();
    }
    String qty = '';
    const units = r'kg|g|mg|litres?|liters?|ml|l|pcs?|pieces?|loaf|loaves|trays?|packets?|packs?|bottles?|boxes?|cans?|dozen|bags?|rolls?';
    final number = r'\d+(?:\.\d+)?';
    final prefix = RegExp('^($number)\\s*($units)\\s+(.+)\$', caseSensitive: false).firstMatch(line);
    final suffix = RegExp('^(.+?)\\s*[-–—,:]?\\s+($number)\\s*($units)\$', caseSensitive: false).firstMatch(line);
    final multiplier = RegExp(r'^(.+?)\s*[x×]\s*(\d+(?:\.\d+)?)$', caseSensitive: false).firstMatch(line);
    if (prefix != null) {
      qty = '${prefix.group(1)} ${prefix.group(2)}';
      line = prefix.group(3)!.trim();
    } else if (suffix != null) {
      qty = '${suffix.group(2)} ${suffix.group(3)}';
      line = suffix.group(1)!.trim();
    } else if (multiplier != null) {
      qty = multiplier.group(2)!;
      line = multiplier.group(1)!.trim();
    }
    if (line.isNotEmpty) {
      result.add(ShoppingItem(name: line, quantity: qty, estimatedPrice: price));
    }
  }
  return result;
}
