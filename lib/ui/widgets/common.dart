import 'package:flutter/material.dart';
import '../../models/shopping.dart';
import '../theme.dart';

IconData categoryIcon(ListCategory category) => switch (category) {
  ListCategory.groceries => Icons.local_grocery_store_outlined,
  ListCategory.household => Icons.home_outlined,
  ListCategory.personal => Icons.spa_outlined,
  ListCategory.gifts => Icons.card_giftcard_outlined,
  ListCategory.other => Icons.shopping_bag_outlined,
};

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: context.colors.outlineVariant)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
  );
}

class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650), child: child));
}

class ProgressTrack extends StatelessWidget {
  const ProgressTrack({super.key, required this.value, this.color, this.background, this.height = 7});
  final double value;
  final Color? color, background;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(99),
    child: LinearProgressIndicator(
      value: value.clamp(0.0, 1.0).toDouble(), minHeight: height,
      backgroundColor: background ?? context.colors.outlineVariant, color: color ?? context.colors.primary,
    ),
  );
}

class BlankSlate extends StatelessWidget {
  const BlankSlate({super.key, required this.icon, required this.title, required this.message, this.action});
  final IconData icon;
  final String title, message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 35),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 76, height: 76, decoration: BoxDecoration(color: context.softGreen, borderRadius: BorderRadius.circular(26)),
        child: Icon(icon, size: 34, color: context.colors.primary)),
      const SizedBox(height: 20), Text(title, style: context.fonts.titleLarge, textAlign: TextAlign.center),
      const SizedBox(height: 8), Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.muted, height: 1.5)),
      if (action != null) ...[const SizedBox(height: 20), action!],
    ]),
  );
}

class StorageNotice extends StatelessWidget {
  const StorageNotice({super.key, required this.message});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null ? const SizedBox.shrink() : Container(
    width: double.infinity, padding: const EdgeInsets.all(12),
    color: context.colors.errorContainer, child: Text(message!, style: TextStyle(color: context.colors.onErrorContainer)),
  );
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

Future<bool> confirm(BuildContext context, String title, String message, {String action = 'Continue'}) async =>
  await showDialog<bool>(context: context, builder: (context) => AlertDialog(
    title: Text(title), content: Text(message),
    actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action))],
  )) ?? false;

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: context.fonts.titleMedium)),
    if (trailing != null) trailing!,
  ]);
}

class BudgetPanel extends StatelessWidget {
  const BudgetPanel({super.key, required this.list, required this.currency});
  final ShoppingList list;
  final String currency;
  @override
  Widget build(BuildContext context) {
    final budget = list.budget;
    final spent = list.spent;
    final remaining = list.remainingBudget;
    final over = remaining != null && remaining < 0;
    final almost = budget != null && budget > 0 && list.budgetProgress >= .8;
    final highlight = over || almost ? const Color(0xFFFFD28A) : const Color(0xFFB6E9C7);
    const secondary = Color(0xFFCCE8D6);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: context.dark ? [const Color(0xFF244D34), const Color(0xFF173526)] : [const Color(0xFF16794B), const Color(0xFF105A38)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.account_balance_wallet_outlined, color: secondary, size: 20),
          const SizedBox(width: 8),
          Text(budget == null ? 'Spending' : 'Shopping budget', style: const TextStyle(color: secondary, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (budget != null) Text('${(list.budgetProgress * 100).round()}% used', style: TextStyle(color: highlight, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _BudgetMetric(label: 'Recorded spending', value: money(spent, currency))),
          if (remaining != null) ...[
            const SizedBox(width: 12),
            Expanded(child: _BudgetMetric(label: over ? 'Over budget' : 'Budget left', value: money(remaining.abs(), currency), color: highlight)),
          ],
        ]),
        if (budget != null) ...[
          const SizedBox(height: 18),
          ProgressTrack(value: list.budgetProgress, color: highlight, background: Colors.white24),
          const SizedBox(height: 10),
          Text('Limit: ${money(budget, currency)}', style: const TextStyle(color: secondary, fontSize: 12)),
        ],
        if (list.unpricedPurchasedCount > 0) ...[
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, size: 16, color: secondary), const SizedBox(width: 6),
            Expanded(child: Text('${list.unpricedPurchasedCount} purchased item(s) have no actual price. Spending is incomplete.', style: const TextStyle(color: secondary, fontSize: 12))),
          ]),
        ],
      ]),
    );
  }
}

class _BudgetMetric extends StatelessWidget {
  const _BudgetMetric({required this.label, required this.value, this.color = Colors.white});
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: Color(0xFFCCE8D6), fontSize: 12)),
    const SizedBox(height: 4),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: color, fontSize: 25, letterSpacing: -.8, fontWeight: FontWeight.w800))),
  ]);
}
