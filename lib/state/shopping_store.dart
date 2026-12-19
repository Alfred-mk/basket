import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping.dart';

class ShoppingStore extends ChangeNotifier {
  ShoppingStore(this._prefs);
  final SharedPreferences _prefs;
  static const storageKey = 'basket.data.v1';
  final List<ShoppingList> _lists = [];
  ThemeMode themeMode = ThemeMode.system;
  String currency = 'KSh';
  String? storageError;
  bool _loadFailed = false;
  Future<void> _pending = Future.value();

  List<ShoppingList> get active => _lists.where((l) => !l.isComplete).toList()
    ..sort((a, b) { final pin = (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0); return pin != 0 ? pin : b.createdAt.compareTo(a.createdAt); });
  List<ShoppingList> get history => _lists.where((l) => l.isComplete).toList()
    ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

  void load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final decoded = (data['lists'] as List? ?? []).map((i) => ShoppingList.fromJson(Map<String, dynamic>.from(i as Map))).toList();
      _lists..clear()..addAll(decoded);
      currency = data['currency'] as String? ?? 'KSh';
      themeMode = ThemeMode.values.firstWhere((m) => m.name == data['themeMode'], orElse: () => ThemeMode.system);
    } catch (_) {
      _loadFailed = true;
      storageError = 'Saved lists could not be loaded. Existing data is protected; restart or restore your data before continuing.';
    }
  }

  void _change() {
    notifyListeners();
    if (_loadFailed) return;
    final snapshot = jsonEncode({
      'lists': _lists.map((l) => l.toJson()).toList(),
      'currency': currency,
      'themeMode': themeMode.name,
    });
    _pending = _pending.then((_) async {
      try {
        if (!await _prefs.setString(storageKey, snapshot)) throw StateError('Could not save');
        if (storageError != null) { storageError = null; notifyListeners(); }
      } catch (_) {
        storageError = 'Changes could not be saved on this device. Make another change to retry.';
        notifyListeners();
      }
    });
  }

  Future<void> flush() => _pending;
  void addList(ShoppingList list) { _lists.add(list); _change(); }
  void updateList(ShoppingList list, {required String name, required ListCategory category, required double? budget, DateTime? shoppingDate}) {
    if (list.isComplete) return;
    list.name = name; list.category = category; list.budget = budget; list.shoppingDate = shoppingDate; _change();
  }
  void removeList(ShoppingList list) { _lists.remove(list); _change(); }
  void pin(ShoppingList list) { list.pinned = !list.pinned; _change(); }
  ShoppingList duplicate(ShoppingList list, {bool remainingOnly = false}) {
    final copy = list.duplicate(remainingOnly: remainingOnly); addList(copy); return copy;
  }
  void addItems(ShoppingList list, Iterable<ShoppingItem> items) {
    if (list.isComplete) return; list.items.addAll(items); _change();
  }
  void updateItem(ShoppingList list, ShoppingItem item, ShoppingItem draft) {
    if (list.isComplete) return;
    item.name = draft.name; item.quantity = draft.quantity; item.notes = draft.notes;
    item.estimatedPrice = draft.estimatedPrice; item.actualPrice = draft.actualPrice; _change();
  }
  void toggleItem(ShoppingList list, ShoppingItem item) {
    if (list.isComplete) return; item.purchased = !item.purchased; _change();
  }
  void deleteItem(ShoppingList list, ShoppingItem item) {
    if (list.isComplete) return; list.items.remove(item); _change();
  }
  void restoreItem(ShoppingList list, ShoppingItem item, int index) {
    if (list.isComplete || list.items.contains(item)) return;
    list.items.insert(index.clamp(0, list.items.length).toInt(), item); _change();
  }
  void complete(ShoppingList list) { list.completedAt = DateTime.now(); list.pinned = false; _change(); }
  void reopen(ShoppingList list) { list.completedAt = null; _change(); }
  void setTheme(ThemeMode mode) { themeMode = mode; _change(); }
  void setCurrency(String value) { currency = value; _change(); }
}
