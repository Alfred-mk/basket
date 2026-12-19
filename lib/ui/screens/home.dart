import 'package:flutter/material.dart';
import '../../models/shopping.dart';
import '../../state/shopping_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'editors.dart';
import 'list_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});
  final ShoppingStore store;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String query = '';
  bool search = false;
  ShoppingStore get store => widget.store;
  Future<void> create() async {
    final list = await showListEditor(context, store.currency);
    if (list == null || !mounted) return;
    store.addList(list);
    setState(() { tab = 0; query = ''; search = false; });
    open(list);
  }
  void open(ShoppingList list) => Navigator.push(context, MaterialPageRoute(builder: (_) => ListDetailScreen(store: store, list: list)));
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) => Scaffold(
    body: SafeArea(child: Column(children: [
      StorageNotice(message: store.storageError),
      Expanded(child: IndexedStack(index: tab, children: [
        _lists(), _history(), SpendingScreen(store: store), SettingsScreen(store: store),
      ])),
    ])),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist_rounded), label: 'My lists'),
        NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
        NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Spending'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
      ]),
  ));

  Widget _lists() {
    final lists = store.active;
    final shown = lists.where((l) => l.name.toLowerCase().contains(query.toLowerCase())).toList();
    final budgeted = lists.where((l) => l.budget != null).toList();
    final budget = budgeted.fold(0.0, (s, l) => s + l.budget!);
    final spent = budgeted.fold(0.0, (s, l) => s + l.spent);
    return ContentWidth(child: Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 22), children: [
        Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: context.colors.primary, borderRadius: BorderRadius.circular(13)), child: Icon(Icons.shopping_basket_outlined, color: context.colors.onPrimary, size: 23)),
          const SizedBox(width: 9), Text('basket.', style: TextStyle(color: context.colors.onSurface, fontWeight: FontWeight.w800, letterSpacing: -1, fontSize: 23)),
          const Spacer(),
          IconButton(tooltip: 'Search lists', icon: Icon(search ? Icons.close : Icons.search), onPressed: () => setState(() { search = !search; if (!search) query = ''; })),
        ]),
        const SizedBox(height: 25),
        Text('My shopping lists', style: context.fonts.headlineLarge),
        const SizedBox(height: 6),
        Text(lists.isEmpty ? 'A little planning goes a long way.' : '${lists.length} active ${lists.length == 1 ? 'list' : 'lists'}', style: TextStyle(color: context.muted)),
        if (search) ...[const SizedBox(height: 16), TextField(autofocus: true, onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Find a shopping list'))],
        const SizedBox(height: 22),
        if (budgeted.isNotEmpty) Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF16794B), Color(0xFF105A38)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.account_balance_wallet_outlined, color: Color(0xFFCCE8D6), size: 20), SizedBox(width: 8),
              Text('Active budgets', style: TextStyle(color: Color(0xFFCCE8D6), fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 12),
            Text(money(budget, store.currency), style: const TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w800, letterSpacing: -1)),
            const SizedBox(height: 17),
            ProgressTrack(value: budget > 0 ? spent / budget : 0, background: Colors.white24, color: spent > budget ? const Color(0xFFFFD28A) : const Color(0xFFB6E9C7)),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(child: Text('${money(spent, store.currency)} recorded', style: const TextStyle(color: Colors.white, fontSize: 12))),
              Text('${budgeted.length} budgeted', style: const TextStyle(color: Color(0xFFCCE8D6), fontSize: 12)),
            ]),
            if (budgeted.any((l) => l.unpricedPurchasedCount > 0)) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Some purchased items have no price.', style: TextStyle(color: Color(0xFFCCE8D6), fontSize: 12))),
          ]),
        ),
        if (budgeted.isEmpty && lists.isNotEmpty) Surface(child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: context.softGreen, borderRadius: BorderRadius.circular(15)), child: Icon(Icons.checklist, color: context.colors.primary)),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${lists.fold(0, (s, l) => s + l.remainingCount)} items to buy', style: context.fonts.titleLarge),
            Text('Across your active shopping lists', style: TextStyle(color: context.muted, fontSize: 12)),
          ])),
        ])),
        const SizedBox(height: 24),
        SectionHeading('Active lists', trailing: Text('${shown.length}', style: TextStyle(color: context.muted))),
        const SizedBox(height: 12),
        if (lists.isEmpty) BlankSlate(icon: Icons.shopping_basket_outlined, title: 'Ready when you are', message: 'Create your first shopping list, then add items one at a time or paste a whole list.'),
        if (lists.isNotEmpty && shown.isEmpty) const BlankSlate(icon: Icons.search_off, title: 'No matching lists', message: 'Try a different search.'),
        for (final list in shown) Padding(padding: const EdgeInsets.only(bottom: 12), child: _ListCard(list: list, currency: store.currency, onTap: () => open(list))),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 12), child: SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: create, icon: const Icon(Icons.add), label: const Text('Create shopping list'),
      ))),
    ]));
  }

  Widget _history() => ContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(20, 25, 20, 20), children: [
    Text('Shopping history', style: context.fonts.headlineLarge), const SizedBox(height: 6),
    Text('Completed trips and reusable lists.', style: TextStyle(color: context.muted)),
    const SizedBox(height: 24),
    if (store.history.isEmpty) const BlankSlate(icon: Icons.history, title: 'No completed trips yet', message: 'Finish a shopping list to see it here.'),
    for (final list in store.history) Padding(padding: const EdgeInsets.only(bottom: 12), child: _ListCard(list: list, currency: store.currency, onTap: () => open(list))),
  ]));
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.currency, required this.onTap});
  final ShoppingList list;
  final String currency;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Surface(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: context.softGreen, borderRadius: BorderRadius.circular(15)), child: Icon(categoryIcon(list.category), color: context.colors.primary)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(list.name, style: context.fonts.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 3),
        Text('${list.category.label} · ${shortDate(list.completedAt ?? list.shoppingDate ?? list.createdAt)}', style: TextStyle(color: context.muted, fontSize: 12)),
      ])),
      if (list.pinned) Icon(Icons.push_pin, size: 17, color: context.colors.primary),
      const SizedBox(width: 6), Icon(Icons.chevron_right, color: context.muted),
    ]),
    const SizedBox(height: 17),
    ProgressTrack(value: list.progress),
    const SizedBox(height: 9),
    Row(children: [
      Text('${list.purchasedCount}/${list.items.length} purchased', style: TextStyle(color: context.muted, fontSize: 12)),
      const Spacer(), Text('${(list.progress * 100).round()}%', style: TextStyle(color: context.colors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
    ]),
    const SizedBox(height: 12), Divider(height: 1, color: context.colors.outlineVariant), const SizedBox(height: 11),
    Row(children: [
      Expanded(child: Text(list.budget == null ? 'No budget set' : 'Budget · ${money(list.budget!, currency)}', style: TextStyle(color: context.muted, fontSize: 12))),
      Flexible(child: Text('${money(list.spent, currency)} recorded', textAlign: TextAlign.right, style: TextStyle(color: list.remainingBudget != null && list.remainingBudget! < 0 ? context.colors.error : context.colors.primary, fontWeight: FontWeight.w700, fontSize: 12))),
    ]),
    if (list.unpricedPurchasedCount > 0) Padding(padding: const EdgeInsets.only(top: 5), child: Text('Spending incomplete · ${list.unpricedPurchasedCount} unpriced', style: TextStyle(color: context.muted, fontSize: 11))),
  ]));
}

class SpendingScreen extends StatefulWidget {
  const SpendingScreen({super.key, required this.store});
  final ShoppingStore store;
  @override
  State<SpendingScreen> createState() => _SpendingScreenState();
}
class _SpendingScreenState extends State<SpendingScreen> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    const months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    final lists = store.history.where((l) => l.completedAt!.month == month.month && l.completedAt!.year == month.year).toList();
    final total = lists.fold(0.0, (s, l) => s + l.spent);
    final missing = lists.fold(0, (s, l) => s + l.unpricedPurchasedCount);
    final knownBudgetLists = lists.where((l) => l.budget != null && l.unpricedPurchasedCount == 0).toList();
    final under = knownBudgetLists.where((l) => l.remainingBudget! >= 0).length;
    return ContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(20, 25, 20, 20), children: [
      Text('My spending', style: context.fonts.headlineLarge),
      const SizedBox(height: 6), Text('Based on recorded prices from completed trips.', style: TextStyle(color: context.muted)),
      const SizedBox(height: 22),
      Row(children: [
        IconButton.outlined(tooltip: 'Previous month', onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)), icon: const Icon(Icons.chevron_left)),
        Expanded(child: Text('${months[month.month - 1]} ${month.year}', textAlign: TextAlign.center, style: context.fonts.titleMedium)),
        IconButton.outlined(tooltip: 'Next month', onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)), icon: const Icon(Icons.chevron_right)),
      ]),
      const SizedBox(height: 16),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Recorded expenditure', style: TextStyle(color: context.muted)),
        const SizedBox(height: 8), Text(money(total, store.currency), style: context.fonts.headlineLarge?.copyWith(color: context.colors.primary)),
        const SizedBox(height: 7),
        Text('${lists.length} completed trips${missing > 0 ? ' · $missing unpriced items' : ''}', style: TextStyle(color: context.muted, fontSize: 13)),
      ])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${lists.fold(0, (s, l) => s + l.purchasedCount)}', style: context.fonts.headlineMedium), const Text('Items purchased'),
        ]))),
        const SizedBox(width: 10),
        Expanded(child: Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$under/${knownBudgetLists.length}', style: context.fonts.headlineMedium), const Text('Within budget'),
        ]))),
      ]),
      const SizedBox(height: 24),
      SectionHeading('Spending by category'), const SizedBox(height: 12),
      if (lists.isEmpty) const BlankSlate(icon: Icons.bar_chart_outlined, title: 'No spending this month', message: 'Complete a shopping trip and record prices to see your spending breakdown.')
      else Surface(child: Column(children: [
        for (final category in ListCategory.values) ...[
          Row(children: [
            Icon(categoryIcon(category), size: 19, color: context.colors.primary), const SizedBox(width: 9),
            Expanded(child: Text(category.label, style: context.fonts.titleSmall)),
            Text(money(lists.where((l) => l.category == category).fold(0.0, (s, l) => s + l.spent), store.currency), style: context.fonts.titleSmall),
          ]),
          const SizedBox(height: 9),
          ProgressTrack(value: total == 0 ? 0 : lists.where((l) => l.category == category).fold(0.0, (s, l) => s + l.spent) / total),
          const SizedBox(height: 18),
        ],
      ])),
      const SizedBox(height: 10),
      Text('Within-budget totals exclude trips with missing actual prices or no budget.', style: TextStyle(color: context.muted, fontSize: 12)),
    ]));
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});
  final ShoppingStore store;
  @override
  Widget build(BuildContext context) => ContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(20, 25, 20, 20), children: [
    Text('Settings', style: context.fonts.headlineLarge), const SizedBox(height: 6),
    Text('Make Basket yours.', style: TextStyle(color: context.muted)), const SizedBox(height: 26),
    SectionHeading('Appearance'), const SizedBox(height: 10),
    Surface(child: Column(children: [
      for (final mode in ThemeMode.values) RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero,
        title: Text(switch(mode) { ThemeMode.system => 'System default', ThemeMode.light => 'Light', ThemeMode.dark => 'Dark' }),
        secondary: Icon(switch(mode) { ThemeMode.system => Icons.brightness_auto_outlined, ThemeMode.light => Icons.light_mode_outlined, ThemeMode.dark => Icons.dark_mode_outlined }),
        value: mode, groupValue: store.themeMode, onChanged: (v) { if (v != null) store.setTheme(v); }),
    ])),
    const SizedBox(height: 24),
    SectionHeading('Currency'), const SizedBox(height: 10),
    Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButton<String>(value: store.currency, isExpanded: true,
        items: const [
          DropdownMenuItem(value: 'KSh', child: Text('Kenyan shilling (KSh)')),
          DropdownMenuItem(value: 'UGX', child: Text('Ugandan shilling (UGX)')),
          DropdownMenuItem(value: 'TZS', child: Text('Tanzanian shilling (TZS)')),
          DropdownMenuItem(value: 'ZAR', child: Text('South African rand (ZAR)')),
          DropdownMenuItem(value: 'USD', child: Text('US dollar (USD)')),
          DropdownMenuItem(value: 'EUR', child: Text('Euro (EUR)')),
          DropdownMenuItem(value: 'GBP', child: Text('British pound (GBP)')),
        ],
        onChanged: (value) async {
          if (value == null || value == store.currency) return;
          if (store.active.isEmpty && store.history.isEmpty) { store.setCurrency(value); return; }
          final ok = await confirm(context, 'Change currency label?', 'Existing amounts will keep their numerical values. Basket does not convert currencies.', action: 'Change label');
          if (ok) { store.setCurrency(value); }
        }),
      const SizedBox(height: 10), Text('Currency is a display preference; no exchange rates are applied.', style: TextStyle(color: context.muted, fontSize: 12)),
    ])),
    const SizedBox(height: 24),
    SectionHeading('Your data'), const SizedBox(height: 10),
    Surface(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.phone_android_outlined, color: context.colors.primary), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Stored on this device', style: context.fonts.titleMedium), const SizedBox(height: 5),
        Text('Your lists work offline. No account or server is required. Uninstalling may remove local data.', style: TextStyle(color: context.muted, height: 1.4)),
      ])),
    ])),
    const SizedBox(height: 24),
    Text('Basket · 1.0.0', textAlign: TextAlign.center, style: TextStyle(color: context.muted, fontSize: 12)),
  ]));
}
