import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/shopping.dart';
import '../../services/text_import.dart';
import '../theme.dart';
import '../widgets/common.dart';

String? _priceError(String? text, {bool positive = false}) {
  if (text == null || text.trim().isEmpty) return positive ? 'Enter a budget amount' : null;
  final value = double.tryParse(text.trim().replaceAll(',', ''));
  if (value == null || !value.isFinite || value < 0 || (positive && value == 0)) return positive ? 'Enter an amount greater than zero' : 'Enter a valid non-negative amount';
  return null;
}
double? _price(String text) => double.tryParse(text.trim().replaceAll(',', ''));

Future<ShoppingList?> showListEditor(BuildContext context, String currency, {ShoppingList? list}) => showModalBottomSheet<ShoppingList>(
  context: context, isScrollControlled: true, useSafeArea: true,
  builder: (_) => _ListEditor(list: list, currency: currency),
);

class _ListEditor extends StatefulWidget {
  const _ListEditor({required this.currency, this.list});
  final String currency;
  final ShoppingList? list;
  @override
  State<_ListEditor> createState() => _ListEditorState();
}
class _ListEditorState extends State<_ListEditor> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.list?.name ?? '');
  late final budget = TextEditingController(text: widget.list?.budget?.toString() ?? '');
  late bool hasBudget = widget.list?.budget != null;
  late ListCategory category = widget.list?.category ?? ListCategory.groceries;
  late DateTime? date = widget.list?.shoppingDate;
  @override
  void dispose() { name.dispose(); budget.dispose(); super.dispose(); }
  void save() {
    if (!form.currentState!.validate()) return;
    Navigator.pop(context, ShoppingList(name: name.text.trim(), budget: hasBudget ? _price(budget.text) : null, category: category, shoppingDate: date));
  }
  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(22, 0, 22, 20 + MediaQuery.viewInsetsOf(context).bottom),
    child: Form(key: form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.list == null ? 'New shopping list' : 'Edit shopping list', style: context.fonts.headlineMedium),
      const SizedBox(height: 6), Text('Plan what you need, at your own pace.', style: TextStyle(color: context.muted)),
      const SizedBox(height: 24),
      TextFormField(controller: name, autofocus: widget.list == null, textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'List name', hintText: 'e.g. Weekly groceries'),
        validator: (v) => v == null || v.trim().isEmpty ? 'Enter a list name' : null),
      const SizedBox(height: 18), Text('Category', style: context.fonts.titleSmall),
      const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 6, children: [
        for (final c in ListCategory.values) ChoiceChip(label: Text(c.label), avatar: Icon(categoryIcon(c), size: 17),
          selected: category == c, onSelected: (_) => setState(() => category = c)),
      ]),
      const SizedBox(height: 18),
      Surface(child: Column(children: [
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Set a budget', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Optional — track your spending'), value: hasBudget, onChanged: (v) => setState(() => hasBudget = v)),
        if (hasBudget) ...[
          const SizedBox(height: 12), TextFormField(controller: budget, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Budget amount', prefixText: '${widget.currency} '),
            validator: (v) => hasBudget ? _priceError(v, positive: true) : null),
        ],
      ])),
      const SizedBox(height: 14),
      Surface(padding: EdgeInsets.zero, child: ListTile(
        leading: Icon(Icons.calendar_today_outlined, color: context.colors.primary),
        title: const Text('Shopping date'), subtitle: Text(date == null ? 'Optional' : shortDate(date!)),
        trailing: date == null ? const Icon(Icons.chevron_right) : IconButton(tooltip: 'Clear date', onPressed: () => setState(() => date = null), icon: const Icon(Icons.close)),
        onTap: () async {
          final now = DateTime.now();
          final value = await showDatePicker(context: context, initialDate: date ?? now, firstDate: DateTime(2000), lastDate: DateTime(2100));
          if (value != null && mounted) setState(() => date = value);
        },
      )),
      const SizedBox(height: 22),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: save, child: Text(widget.list == null ? 'Create list' : 'Save changes'))),
    ])),
  ));
}

Future<ShoppingItem?> showItemEditor(BuildContext context, String currency, {ShoppingItem? item, bool autofocus = true}) => showModalBottomSheet<ShoppingItem>(
  context: context, isScrollControlled: true, useSafeArea: true,
  builder: (_) => _ItemEditor(item: item, currency: currency, autofocus: autofocus),
);

class _ItemEditor extends StatefulWidget {
  const _ItemEditor({required this.currency, this.item, required this.autofocus});
  final String currency;
  final ShoppingItem? item;
  final bool autofocus;
  @override
  State<_ItemEditor> createState() => _ItemEditorState();
}
class _ItemEditorState extends State<_ItemEditor> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.item?.name ?? '');
  late final quantity = TextEditingController(text: widget.item?.quantity ?? '');
  late final estimated = TextEditingController(text: widget.item?.estimatedPrice?.toString() ?? '');
  late final actual = TextEditingController(text: widget.item?.actualPrice?.toString() ?? '');
  late final notes = TextEditingController(text: widget.item?.notes ?? '');
  @override
  void dispose() { name.dispose(); quantity.dispose(); estimated.dispose(); actual.dispose(); notes.dispose(); super.dispose(); }
  void save() {
    if (!form.currentState!.validate()) return;
    Navigator.pop(context, ShoppingItem(name: name.text.trim(), quantity: quantity.text.trim(), notes: notes.text.trim(),
      estimatedPrice: _price(estimated.text), actualPrice: _price(actual.text), purchased: widget.item?.purchased ?? false));
  }
  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(22, 0, 22, 20 + MediaQuery.viewInsetsOf(context).bottom),
    child: Form(key: form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.item == null ? 'Add item' : 'Edit item', style: context.fonts.headlineMedium),
      const SizedBox(height: 6), Text('Only the item name is required.', style: TextStyle(color: context.muted)),
      const SizedBox(height: 22),
      TextFormField(controller: name, autofocus: widget.autofocus, textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Item name', hintText: 'e.g. Rice'),
        validator: (v) => v == null || v.trim().isEmpty ? 'Enter an item name' : null),
      const SizedBox(height: 12),
      TextFormField(controller: quantity, decoration: const InputDecoration(labelText: 'Quantity (optional)', hintText: 'e.g. 2 kg, 1 tray, 3 bottles')),
      const SizedBox(height: 20), Text('Prices', style: context.fonts.titleMedium), const SizedBox(height: 6),
      Text('Enter the total price for the full quantity, not the unit price.', style: TextStyle(color: context.muted, fontSize: 13)),
      const SizedBox(height: 12),
      TextFormField(controller: estimated, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: 'Estimated total', prefixText: '${widget.currency} '), validator: (v) => _priceError(v)),
      const SizedBox(height: 12),
      TextFormField(controller: actual, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: 'Actual paid', prefixText: '${widget.currency} '), validator: (v) => _priceError(v)),
      const SizedBox(height: 12),
      TextFormField(controller: notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes (optional)', hintText: 'Brand, size or preference')),
      const SizedBox(height: 22),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: save, child: Text(widget.item == null ? 'Add item' : 'Save item'))),
    ])),
  ));
}

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key, required this.currency, required this.existingNames});
  final String currency;
  final Set<String> existingNames;
  @override
  State<ImportScreen> createState() => _ImportScreenState();
}
class _ImportScreenState extends State<ImportScreen> {
  final controller = TextEditingController();
  List<ShoppingItem> parsed = [];
  final Set<String> selected = {};
  bool review = false;
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  void extract() {
    final items = parseShoppingText(controller.text);
    final seen = {...widget.existingNames};
    setState(() {
      parsed = items;
      selected.clear();
      for (final i in parsed) {
        if (seen.add(i.name.toLowerCase().trim())) selected.add(i.id);
      }
      review = true;
    });
    FocusScope.of(context).unfocus();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(review ? 'Review items' : 'Import from text')),
    body: SafeArea(child: ContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), children: [
      if (!review) ...[
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: context.softGreen, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.content_paste_go_outlined, size: 32, color: context.colors.primary), const SizedBox(height: 12),
            Text('From text to checklist', style: context.fonts.titleLarge), const SizedBox(height: 7),
            Text('Paste a WhatsApp message, note, or a list of items. Review them before adding.', style: TextStyle(color: context.muted, height: 1.5)),
          ])),
        const SizedBox(height: 20),
        TextField(controller: controller, maxLines: 9, decoration: const InputDecoration(
          alignLabelWithHint: true, labelText: 'Shopping list text', hintText: '2kg rice\nBread x2\nEggs - 1 tray\nSugar 2kg - KSh 350'),
          onChanged: (_) => setState(() {})),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () async {
          final data = await Clipboard.getData(Clipboard.kTextPlain);
          if (!mounted) return;
          final value = data?.text;
          if (value == null || value.trim().isEmpty) { toast(context, 'No text on your clipboard'); return; }
          setState(() => controller.text = value);
        }, icon: const Icon(Icons.content_paste), label: const Text('Paste from clipboard')),
      ] else ...[
        Text('${parsed.length} items found', style: context.fonts.headlineMedium),
        const SizedBox(height: 6),
        Text('Duplicates are unchecked by default. Tap an item to correct its name, quantity or price.', style: TextStyle(color: context.muted)),
        const SizedBox(height: 16),
        Row(children: [
          Text('${selected.length} selected', style: context.fonts.titleMedium), const Spacer(),
          TextButton(onPressed: () => setState(() {
            if (selected.length == parsed.length) { selected.clear(); } else { selected.addAll(parsed.map((i) => i.id)); }
          }), child: Text(selected.length == parsed.length ? 'Clear all' : 'Select all')),
        ]),
        if (parsed.isEmpty) const BlankSlate(icon: Icons.playlist_add, title: 'No items found', message: 'Go back and add an item on each line.'),
        for (final item in parsed) Padding(padding: const EdgeInsets.only(bottom: 8), child: Surface(padding: EdgeInsets.zero, child: Row(children: [
          Checkbox(value: selected.contains(item.id), onChanged: (v) => setState(() { if (v == true) { selected.add(item.id); } else { selected.remove(item.id); } })),
          Expanded(child: ListTile(contentPadding: EdgeInsets.zero,
            title: Text(item.name), subtitle: Text([
              if (item.quantity.isNotEmpty) item.quantity,
              if (item.estimatedPrice != null) 'Est. ${money(item.estimatedPrice!, widget.currency)}',
              if (widget.existingNames.contains(item.name.toLowerCase().trim())) 'Already on list',
            ].join(' · ')),
            onTap: () async {
              final draft = await showItemEditor(context, widget.currency, item: item, autofocus: false);
              if (draft != null && mounted) setState(() { item.name = draft.name; item.quantity = draft.quantity; item.notes = draft.notes; item.estimatedPrice = draft.estimatedPrice; item.actualPrice = draft.actualPrice; });
            })),
          const Padding(padding: EdgeInsets.only(right: 10), child: Icon(Icons.edit_outlined, size: 19)),
        ]))),
        TextButton.icon(onPressed: () => setState(() => review = false), icon: const Icon(Icons.arrow_back), label: const Text('Edit pasted text')),
      ],
    ]))),
    bottomNavigationBar: SafeArea(child: ContentWidth(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: review ? (selected.isEmpty ? null : () => Navigator.pop(context, parsed.where((i) => selected.contains(i.id)).toList()))
          : (controller.text.trim().isEmpty ? null : extract),
        icon: Icon(review ? Icons.playlist_add_check : Icons.auto_fix_high_outlined),
        label: Text(review ? 'Add ${selected.length} items to list' : 'Extract items'),
      )),
    ))),
  );
}
