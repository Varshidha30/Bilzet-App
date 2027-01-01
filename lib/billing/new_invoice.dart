import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';
import 'models.dart';
import 'provider.dart';
import 'totals.dart';
import '../core/theme/app_colors.dart';
import '../features/customers/models/customer_model.dart';

/// Walk-in sentinel returned by CustomerPickerScreen via context.pop().
/// A plain String so both files can reference the same value easily.
const kWalkInCustomer = 'WALK_IN';

class NewInvoiceScreen extends ConsumerWidget {
  const NewInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extState = ref.watch(extendedBillProvider);
    final bill = extState.bill;
    final notifier = ref.read(extendedBillProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('New Invoice')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Customer selection card
        AppCard(
          onTap: () async {
            final picked =
                await context.push<Object?>('/billing/pick-customer');
            if (!context.mounted) return;
            if (picked is CustomerModel) {
              notifier.setCustomerModel(picked);
            } else if (picked == kWalkInCustomer) {
              notifier.setCustomerModel(null); // walk-in
            }
            // null = back button, do nothing
          },
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                extState.selectedCustomer != null
                    ? Icons.person_rounded
                    : (bill.customer == null
                        ? Icons.person_add_alt_1_rounded
                        : Icons.directions_walk_rounded),
                color: AppColors.primary,
              ),
            ),
            title: Text(
              extState.selectedCustomer?.name ??
                  (bill.customer == null
                      ? 'Select Customer'
                      : 'Walk-in Customer'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    extState.selectedCustomer != null || bill.customer != null
                        ? AppColors.textDark
                        : AppColors.textMedium,
              ),
            ),
            subtitle: Text(
              extState.selectedCustomer?.mobile ??
                  (bill.customer == null
                      ? 'Tap to select or use walk-in'
                      : 'No customer registration needed'),
              style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
        const SizedBox(height: 16),

        // Product items
        for (final item in bill.items)
          AppCard(
            child: ListTile(
              title: Text(item.product.name),
              subtitle: Text(
                '${money(item.product.price)} × ${item.qty} = ${money(item.amount)}\nGST ${item.product.gstRate}%',
              ),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: item.qty == 1 ? 'Remove' : 'Decrease',
                  icon: Icon(item.qty == 1 ? Icons.delete : Icons.remove),
                  onPressed: () => notifier.setQty(item.product, item.qty - 1),
                ),
                Text(
                  '${item.qty}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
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
          label: const Text('Add Products'),
        ),
        const SizedBox(height: 16),
        if (bill.items.isNotEmpty) Totals(bill),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            'Preview Invoice',
            onPressed:
                bill.items.isEmpty ? null : () => context.push('/preview'),
          ),
        ),
      ),
    );
  }
}
