import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';
import 'models.dart';
import 'provider.dart';
import 'totals.dart';

class InvoicePreview extends ConsumerWidget {
  const InvoicePreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bill = ref.watch(billProvider);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice preview')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Sri Murugan Stores',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('Pudukkottai, Tamil Nadu'),
              Text('Date: ${now.day}/${now.month}/${now.year}'),
              Text('Bill to: ${bill.customer?.name ?? ''}'),
              const Divider(),
              for (final i in bill.items)
                Row(children: [
                  Expanded(child: Text('${i.product.name} × ${i.qty}')),
                  Text(money(i.amount)),
                ]),
              const Divider(),
              Totals(bill),
            ]),
          ),
        ),
        AppButton('Start new bill', onPressed: () {
          context.go('/dashboard');
          ref.read(billProvider.notifier).clear();
        }),
      ]),
    );
  }
}
