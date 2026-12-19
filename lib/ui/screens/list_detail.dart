import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/shopping.dart';
import '../../state/shopping_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'editors.dart';

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({super.key, required this.store, required this.list});
  final ShoppingStore store;
  final ShoppingList list;
  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  final quick = TextEditingController();
  bool hideBought = false;
  bool shoppingMode = false;
  ShoppingList get list => widget.list;
  ShoppingStore get store => widget.store;
  @override
  void dispose() { quick.dispose(); super.dispose(); }

  void addQuick() {
    final text = quick.text.trim();
    if (text.isEmpty) return;
    store.addItems(list, [ShoppingItem(name: text)]);
    quick.clear();
  }

  Future<void> addDetailed() async {
    final draft = await showItemEditor(context, store.currency);
    if (draft != null && mounted) store.addItems(list, [draft]);
  }

  Future<void> editItem(ShoppingItem item) async {
    final draft = await showItemEditor(context, store.currency, item: item, autofocus: false);
    if (draft != null && mounted) store.updateItem(list, item, draft);
  }

  Future<void> importText() async {
    final items = await Navigator.push<List<ShoppingItem>>(context, MaterialPageRoute(builder: (_) =>
      ImportScreen(currency: store.currency, existingNames: list.items.map((i) => i.name.toLowerCase().trim()).toSet())));
    if (items != null && items.isNotEmpty && mounted) {
      store.addItems(list, items);
      toast(context, '${items.length} item(s) added');
    }
  }

  Future<void> copyList() async {
    final buffer = StringBuffer(list.name);
    if (list.budget != null) buffer.write('\nBudget: ${money(list.budget!, store.currency)}');
    for (final item in list.items) {
      buffer.write('\n${item.purchased ? '✓' : '•'} ${item.name}${item.quantity.isEmpty ? '' : ' — ${item.quantity}'}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) toast(context, 'List copied. Paste it into WhatsApp, messages or notes.');
  }

  Future<void> finish() async {
    if (list.items.isEmpty) return;
    var carry = false;
    if (list.remainingCount > 0) {
      final result = await showDialog<String>(context: context, builder: (context) => AlertDialog(
        title: const Text('Finish this shopping trip?'),
        content: Text('${list.remainingCount} item(s) are not purchased. You can carry them into a new list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep shopping')),
          TextButton(onPressed: () => Navigator.pop(context, 'finish'), child: const Text('Finish anyway')),
          FilledButton(onPressed: () => Navigator.pop(context, 'carry'), child: const Text('Carry forward & finish')),
        ],
      ));
      if (result == null || !mounted) return;
      carry = result == 'carry';
    }
    if (carry) store.duplicate(list, remainingOnly: true);
    store.complete(list);
    if (!mounted) return;
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => SummaryScreen(store: store, list: list)));
    if (mounted) Navigator.pop(context);
  }

  Future<void> handleMenu(String action) async {
    switch (action) {
      case 'edit':
        final draft = await showListEditor(context, store.currency, list: list);
        if (draft != null && mounted) store.updateList(list, name: draft.name, category: draft.category, budget: draft.budget, shoppingDate: draft.shoppingDate);
        break;
      case 'duplicate':
        final copy = store.duplicate(list);
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ListDetailScreen(store: store, list: copy)));
        break;
      case 'pin':
        store.pin(list);
        break;
      case 'reopen':
        store.reopen(list);
        break;
      case 'delete':
        final ok = await confirm(context, 'Delete this list?', 'All items and recorded prices in this list will be deleted.', action: 'Delete');
        if (ok && mounted) { store.removeList(list); Navigator.pop(context); }
        break;
    }
  }

  void deleteItem(ShoppingItem item) {
    final index = list.items.indexOf(item);
    store.deleteItem(list, item);
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text('${item.name} removed'),
      action: SnackBarAction(label: 'Undo', onPressed: () => store.restoreItem(list, item, index)),
    ));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) {
    final remaining = list.items.where((i) => !i.purchased).toList();
    final bought = list.items.where((i) => i.purchased).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(shoppingMode && !list.isComplete ? 'Shopping mode' : 'Shopping list', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(tooltip: 'Copy list as text', onPressed: copyList, icon: const Icon(Icons.ios_share_outlined)),
          PopupMenuButton<String>(onSelected: handleMenu, itemBuilder: (_) => [
            if (!list.isComplete) ...[
              const PopupMenuItem(value: 'edit', child: Text('Edit list')),
              PopupMenuItem(value: 'pin', child: Text(list.pinned ? 'Unpin list' : 'Pin list')),
            ] else const PopupMenuItem(value: 'reopen', child: Text('Reopen list')),
            const PopupMenuItem(value: 'duplicate', child: Text('Duplicate list')),
            const PopupMenuItem(value: 'delete', child: Text('Delete list')),
          ]),
        ],
      ),
      body: SafeArea(child: ContentWidth(child: Column(children: [
        StorageNotice(message: store.storageError),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(list.name, style: context.fonts.headlineMedium),
              const SizedBox(height: 6),
              Text('${list.category.label} · ${shortDate(list.shoppingDate ?? list.createdAt)}${list.isComplete ? ' · Completed' : ''}', style: TextStyle(color: context.muted)),
            ])),
            if (!list.isComplete) IconButton(
              tooltip: shoppingMode ? 'Exit shopping mode' : 'Enter shopping mode',
              onPressed: () => setState(() => shoppingMode = !shoppingMode),
              style: IconButton.styleFrom(backgroundColor: context.softGreen, foregroundColor: context.colors.primary),
              icon: Icon(shoppingMode ? Icons.view_agenda_outlined : Icons.shopping_cart_checkout_outlined),
            ),
          ]),
          const SizedBox(height: 20),
          BudgetPanel(list: list, currency: store.currency),
          const SizedBox(height: 16),
          Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Shopping progress', style: context.fonts.titleMedium),
                const SizedBox(height: 4),
                Text('${list.purchasedCount} of ${list.items.length} items purchased', style: TextStyle(color: context.muted, fontSize: 13)),
              ])),
              Text('${(list.progress * 100).round()}%', style: context.fonts.titleLarge?.copyWith(color: context.colors.primary)),
            ]),
            const SizedBox(height: 12),
            ProgressTrack(value: list.progress),
          ])),
          if (!shoppingMode) ...[
            const SizedBox(height: 14),
            if (!list.isComplete) Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: addDetailed, icon: const Icon(Icons.add_circle_outline), label: const Text('Add details'))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(onPressed: importText, icon: const Icon(Icons.content_paste_go_outlined), label: const Text('Paste text'))),
            ]),
            if (list.estimatedCount > 0) Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [
              Expanded(child: Text('Estimated total · ${list.estimatedCount}/${list.items.length} priced', style: TextStyle(color: context.muted, fontSize: 12))),
              Text(money(list.estimatedTotal, store.currency), style: context.fonts.titleSmall),
            ])),
          ],
          const SizedBox(height: 22),
          if (list.items.isEmpty) BlankSlate(icon: Icons.checklist_outlined, title: 'Your list is empty', message: 'Add an item below or paste an existing shopping list.', action: list.isComplete ? null : OutlinedButton.icon(onPressed: importText, icon: const Icon(Icons.content_paste), label: const Text('Import list'))),
          if (list.items.isNotEmpty) ...[
            SectionHeading('To buy · ${remaining.length}', trailing: TextButton(onPressed: () => setState(() => hideBought = !hideBought), child: Text(hideBought ? 'Show bought' : 'Hide bought'))),
            const SizedBox(height: 8),
            if (remaining.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text('All items checked off!', style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w600))),
            for (final item in remaining) _item(item),
            if (!hideBought && bought.isNotEmpty) ...[
              const SizedBox(height: 20), SectionHeading('Purchased · ${bought.length}'), const SizedBox(height: 8),
              for (final item in bought) _item(item),
            ],
          ],
          const SizedBox(height: 24),
        ])),
        if (!list.isComplete) Container(
          decoration: BoxDecoration(color: context.colors.surface, border: Border(top: BorderSide(color: context.colors.outlineVariant))),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (!shoppingMode) Row(children: [
              Expanded(child: TextField(controller: quick, textCapitalization: TextCapitalization.sentences, textInputAction: TextInputAction.done,
                onSubmitted: (_) => addQuick(), decoration: const InputDecoration(hintText: 'Quick add an item…', prefixIcon: Icon(Icons.add_shopping_cart_outlined)))),
              const SizedBox(width: 8), IconButton.filled(onPressed: addQuick, tooltip: 'Add item', icon: const Icon(Icons.add), style: IconButton.styleFrom(minimumSize: const Size(50, 50))),
            ]),
            if (!shoppingMode) const SizedBox(height: 9),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: list.items.isEmpty ? null : finish,
              icon: const Icon(Icons.check_circle_outline), label: Text(remaining.isEmpty && bought.isNotEmpty ? 'Complete shopping' : 'Finish shopping'))),
          ]),
        ),
        if (list.isComplete) Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => store.reopen(list), icon: const Icon(Icons.refresh), label: const Text('Reopen'))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton.icon(onPressed: () => handleMenu('duplicate'), icon: const Icon(Icons.copy_outlined), label: const Text('Reuse list'))),
        ])),
      ]))),
    );
  });

  Widget _item(ShoppingItem item) => Padding(padding: const EdgeInsets.only(bottom: 7), child: Surface(
    padding: EdgeInsets.zero,
    child: Row(children: [
      Semantics(label: 'Mark ${item.name} ${item.purchased ? 'not purchased' : 'purchased'}', child: Checkbox(
        value: item.purchased, onChanged: list.isComplete ? null : (_) => store.toggleItem(list, item),
        visualDensity: shoppingMode ? VisualDensity.comfortable : VisualDensity.standard, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      )),
      Expanded(child: InkWell(
        onTap: list.isComplete ? null : shoppingMode ? () => store.toggleItem(list, item) : () => editItem(item),
        child: Padding(padding: EdgeInsets.symmetric(vertical: shoppingMode ? 20 : 13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: shoppingMode ? 18 : 15,
            color: item.purchased ? context.muted : context.colors.onSurface, decoration: item.purchased ? TextDecoration.lineThrough : null)),
          if (item.quantity.isNotEmpty || item.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(
            [item.quantity, item.notes].where((s) => s.isNotEmpty).join(' · '), style: TextStyle(color: context.muted, fontSize: 12), maxLines: shoppingMode ? 1 : 3, overflow: TextOverflow.ellipsis)),
        ])),
      )),
      if (!shoppingMode || item.purchased) Padding(padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(onTap: list.isComplete ? null : () => editItem(item), child: Padding(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (item.purchased)
            Text(item.actualPrice == null ? (list.isComplete ? 'Unpriced' : 'Add price') : money(item.actualPrice!, store.currency), style: TextStyle(color: item.actualPrice == null ? context.colors.primary : context.muted, fontSize: 12, fontWeight: FontWeight.w600))
          else if (item.estimatedPrice != null)
            Text('Est. ${money(item.estimatedPrice!, store.currency)}', style: TextStyle(color: context.muted, fontSize: 12)),
          if (!item.purchased && item.estimatedPrice == null && !list.isComplete) Icon(Icons.edit_outlined, color: context.muted, size: 18),
        ])))),
      if (!list.isComplete && !shoppingMode) PopupMenuButton<String>(tooltip: 'Item options', onSelected: (v) { if (v == 'edit') { editItem(item); } else { deleteItem(item); } },
        itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit item')), PopupMenuItem(value: 'delete', child: Text('Delete item'))], iconSize: 20),
      if (list.isComplete || shoppingMode) const SizedBox(width: 12),
    ]),
  ));
}

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.store, required this.list});
  final ShoppingStore store;
  final ShoppingList list;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Close summary', onPressed: () => Navigator.pop(context))),
    body: SafeArea(child: ContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 28), children: [
      Center(child: Container(width: 92, height: 92, decoration: BoxDecoration(color: context.softGreen, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, color: context.colors.primary, size: 52))),
      const SizedBox(height: 20),
      Text('Shopping finished!', textAlign: TextAlign.center, style: context.fonts.headlineMedium),
      const SizedBox(height: 8),
      Text('${list.name} · ${shortDate(list.completedAt ?? DateTime.now())}', style: TextStyle(color: context.muted), textAlign: TextAlign.center),
      const SizedBox(height: 26),
      BudgetPanel(list: list, currency: store.currency),
      const SizedBox(height: 14),
      Surface(child: Column(children: [
        Row(children: [
          Expanded(child: Column(children: [Text('${list.purchasedCount}/${list.items.length}', style: context.fonts.headlineMedium), const Text('Items purchased')])),
          Expanded(child: Column(children: [Text('${list.remainingCount}', style: context.fonts.headlineMedium), const Text('Items remaining')])),
        ]),
        const SizedBox(height: 18), ProgressTrack(value: list.progress),
      ])),
      const SizedBox(height: 22),
      FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: () {
        store.duplicate(list); Navigator.pop(context);
      }, icon: const Icon(Icons.copy_outlined), label: const Text('Reuse this list')),
    ]))),
  );
}
