import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';
import 'models.dart';
import 'provider.dart';
import '../core/theme/app_colors.dart';

/// Legacy CustomerPicker – kept for the /customers route.
/// For the new billing flow, CustomerPickerScreen in features/customers is used.
class CustomerPicker extends ConsumerStatefulWidget {
  const CustomerPicker({super.key});
  @override
  ConsumerState<CustomerPicker> createState() => _CustomerState();
}

class _CustomerState extends ConsumerState<CustomerPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Select Customer')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          AppTextField(
              hint: 'Search name or mobile',
              onChanged: (v) => setState(() => query = v.toLowerCase())),
          const SizedBox(height: 12),
          for (final c in customers.where((c) =>
              c.name.toLowerCase().contains(query) || c.phone.contains(query)))
            AppCard(
              onTap: () {
                ref.read(billProvider.notifier).setCustomer(c);
                ref.read(extendedBillProvider.notifier).setCustomerModel(null);
                context.pop();
              },
              child: ListTile(title: Text(c.name), subtitle: Text(c.phone)),
            ),
        ]),
      );
}

class ProductPicker extends ConsumerStatefulWidget {
  const ProductPicker({super.key});
  @override
  ConsumerState<ProductPicker> createState() => _ProductState();
}

class _ProductState extends ConsumerState<ProductPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final extState = ref.watch(extendedBillProvider);
    final bill = extState.bill;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Products')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppTextField(
            hint: 'Search product',
            onChanged: (v) => setState(() => query = v.toLowerCase())),
        const SizedBox(height: 12),
        for (final p
            in products.where((p) => p.name.toLowerCase().contains(query)))
          AppCard(
            onTap: () {
              final newQty = bill.qtyOf(p.id) + 1;
              ref.read(extendedBillProvider.notifier).setQty(p, newQty);
            },
            child: ListTile(
              title: Text(p.name),
              subtitle: Text('${money(p.price)} + GST ${p.gstRate}%'),
              trailing: bill.qtyOf(p.id) == 0
                  ? const Icon(Icons.add_box_outlined)
                  : Badge(label: Text('${bill.qtyOf(p.id)}')),
            ),
          ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton('Done', onPressed: () => context.pop()),
        ),
      ),
    );
  }
}
