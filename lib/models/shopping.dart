enum ListCategory { groceries, household, personal, gifts, other }

extension ListCategoryLabel on ListCategory {
  String get label => switch (this) {
    ListCategory.groceries => 'Groceries',
    ListCategory.household => 'Household',
    ListCategory.personal => 'Personal',
    ListCategory.gifts => 'Gifts',
    ListCategory.other => 'Other',
  };
}

int _sequence = 0;
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

double? _money(Object? value) =>
    value is num && value.isFinite && value >= 0 ? value.toDouble() : null;

class ShoppingItem {
  ShoppingItem({
    String? id,
    required this.name,
    this.quantity = '',
    this.notes = '',
    this.estimatedPrice,
    this.actualPrice,
    this.purchased = false,
  }) : id = id ?? newId();

  final String id;
  String name;
  String quantity;
  String notes;
  double? estimatedPrice;
  double? actualPrice;
  bool purchased;

  ShoppingItem duplicate({bool resetPurchase = true}) => ShoppingItem(
    name: name,
    quantity: quantity,
    notes: notes,
    estimatedPrice: estimatedPrice,
    actualPrice: resetPurchase ? null : actualPrice,
    purchased: resetPurchase ? false : purchased,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'notes': notes,
    'estimatedPrice': estimatedPrice,
    'actualPrice': actualPrice,
    'purchased': purchased,
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    id: json['id'] as String?,
    name: json['name'] as String,
    quantity: json['quantity'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
    estimatedPrice: _money(json['estimatedPrice']),
    actualPrice: _money(json['actualPrice']),
    purchased: json['purchased'] as bool? ?? false,
  );
}

class ShoppingList {
  ShoppingList({
    String? id,
    required this.name,
    this.category = ListCategory.other,
    this.budget,
    this.shoppingDate,
    DateTime? createdAt,
    this.completedAt,
    this.pinned = false,
    List<ShoppingItem>? items,
  }) : id = id ?? newId(),
       createdAt = createdAt ?? DateTime.now(),
       items = items ?? [];

  final String id;
  String name;
  ListCategory category;
  double? budget;
  DateTime? shoppingDate;
  final DateTime createdAt;
  DateTime? completedAt;
  bool pinned;
  final List<ShoppingItem> items;

  bool get isComplete => completedAt != null;
  int get purchasedCount => items.where((i) => i.purchased).length;
  int get remainingCount => items.length - purchasedCount;
  int get unpricedPurchasedCount => items.where((i) => i.purchased && i.actualPrice == null).length;
  int get estimatedCount => items.where((i) => i.estimatedPrice != null).length;
  double get progress => items.isEmpty ? 0 : purchasedCount / items.length;
  double get spent => items.where((i) => i.purchased).fold(0.0, (sum, i) => sum + (i.actualPrice ?? 0));
  double get estimatedTotal => items.fold(0.0, (sum, i) => sum + (i.estimatedPrice ?? 0));
  double? get remainingBudget => budget == null ? null : budget! - spent;
  double get budgetProgress => budget == null || budget == 0 ? 0 : spent / budget!;

  ShoppingList duplicate({bool remainingOnly = false}) => ShoppingList(
    name: remainingOnly ? '$name — remaining' : '$name (copy)',
    category: category,
    budget: remainingOnly ? null : budget,
    items: items.where((i) => !remainingOnly || !i.purchased).map((i) => i.duplicate()).toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'budget': budget,
    'shoppingDate': shoppingDate?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'pinned': pinned,
    'items': items.map((i) => i.toJson()).toList(),
  };

  factory ShoppingList.fromJson(Map<String, dynamic> json) => ShoppingList(
    id: json['id'] as String?,
    name: json['name'] as String,
    category: ListCategory.values.firstWhere(
      (c) => c.name == json['category'], orElse: () => ListCategory.other),
    budget: _money(json['budget']),
    shoppingDate: DateTime.tryParse(json['shoppingDate'] as String? ?? ''),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
    pinned: json['pinned'] as bool? ?? false,
    items: (json['items'] as List? ?? []).map((i) => ShoppingItem.fromJson(Map<String, dynamic>.from(i as Map))).toList(),
  );
}

String money(double value, String currency) {
  final negative = value < 0;
  final parts = value.abs().toStringAsFixed(value.abs() % 1 == 0 ? 0 : 2).split('.');
  final grouped = parts.first.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${negative ? '−' : ''}$currency $grouped${parts.length > 1 ? '.${parts[1]}' : ''}';
}

String shortDate(DateTime date) {
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${date.day} ${months[date.month - 1]}';
}
