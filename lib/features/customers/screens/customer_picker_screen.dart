/// Customer picker used from the billing flow.
/// Returns:
///   CustomerModel  → registered customer selected
///   _WalkInSentinel (from billing/new_invoice.dart) → walk-in chosen
///   null           → back button pressed (no change)
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../billing/new_invoice.dart' show kWalkInCustomer;
import '../../../core/theme/app_colors.dart';
import '../models/customer_model.dart';
import '../providers/customer_provider.dart';

class CustomerPickerScreen extends ConsumerStatefulWidget {
  const CustomerPickerScreen({super.key});

  @override
  ConsumerState<CustomerPickerScreen> createState() =>
      _CustomerPickerScreenState();
}

class _CustomerPickerScreenState extends ConsumerState<CustomerPickerScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CustomerModel> _filtered(List<CustomerModel> all) {
    if (_query.trim().isEmpty) return all;
    final q = _query.toLowerCase();
    return all
        .where((c) => c.name.toLowerCase().contains(q) || c.mobile.contains(q))
        .toList();
  }

  void _selectCustomer(CustomerModel customer) {
    ref.read(selectedCustomerProvider.notifier).select(customer);
    context.pop(customer);
  }

  void _selectWalkIn() {
    ref.read(selectedCustomerProvider.notifier).select(null);
    context.pop(kWalkInCustomer);
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerProvider);
    final filtered = _filtered(customers);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Customer'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await context.push('/customers/add');
            },
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const Text('New'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search by name or mobile',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textLight),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Walk-in customer tile
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Material(
              color: const Color(0xFFF0F7FF),
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _selectWalkIn,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.directions_walk_rounded,
                          color: AppColors.primary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Walk-in Customer',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary),
                            ),
                            Text(
                              'No customer details required',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.textMedium),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.textLight),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(
                    hasQuery: _query.isNotEmpty,
                    onAddNew: () => context.push('/customers/add'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _CustomerPickTile(
                      customer: filtered[i],
                      onTap: () => _selectCustomer(filtered[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CustomerPickTile extends StatelessWidget {
  const _CustomerPickTile({required this.customer, required this.onTap});
  final CustomerModel customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    customer.name[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
                    Text(
                      customer.mobile,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textMedium),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasQuery, required this.onAddNew});
  final bool hasQuery;
  final VoidCallback onAddNew;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasQuery
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              size: 56,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 14),
            Text(
              hasQuery ? 'No customers found' : 'No customers yet',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery
                  ? 'Try a different name or mobile.'
                  : 'Add a customer or use Walk-in.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
            ),
            if (!hasQuery) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAddNew,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add Customer'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
