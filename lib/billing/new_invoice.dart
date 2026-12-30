import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';
import 'models.dart';
import 'provider.dart';
import 'totals.dart';

class NewInvoiceScreen extends ConsumerWidget {
  const NewInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bill = ref.watch(billProvider);
    final notifier = ref.read(billProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('New invoice')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(
          onTap: () => context.push('/customers'),
          child: ListTile(
            leading: const Icon(Icons.person),
            title: Text(bill.customer?.name ?? 'Select customer'),
            subtitle: Text(bill.customer?.phone ?? 'Needed for the bill'),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
        for (final item in bill.items)
          AppCard(
            child: ListTile(
              title: Text(item.product.name),
              subtitle: Text(
                  '${money(item.product.price)} × ${item.qty} = ${money(item.amount)}\nGST ${item.product.gstRate}%'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: item.qty == 1 ? 'Remove' : 'Decrease',
                  icon: Icon(item.qty == 1 ? Icons.delete : Icons.remove),
                  onPressed: () => notifier.setQty(item.product, item.qty - 1),
                ),
                Text('${item.qty}'),
                IconButton(
                  tooltip: 'Increase',
                  icon: const Icon(Icons.add),
                  onPressed: () => notifier.setQty(item.product, item.qty + 1),
                ),
              ]),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => context.push('/products'),
          icon: const Icon(Icons.add),
          label: const Text('Add products'),
        ),
        const SizedBox(height: 16),
        Totals(bill),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton('Preview invoice',
              onPressed: bill.customer == null || bill.items.isEmpty
                  ? null
                  : () => context.push('/preview')),
        ),
      ),
    );
  }
}
