import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../models/customer_model.dart';
import '../providers/customer_provider.dart';
import '../../invoices/models/invoice_model.dart';
import '../../invoices/providers/invoice_provider.dart';
import '../../../billing/models.dart' show money;

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customerProvider);
    final customer = customers.where((c) => c.id == customerId).firstOrNull;

    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer')),
        body: const Center(child: Text('Customer not found.')),
      );
    }

    final allInvoices = ref.watch(invoiceProvider);
    final customerInvoices =
        allInvoices.where((inv) => inv.customer?.id == customerId).toList();

    final totalPurchase =
        customerInvoices.fold(0, (s, i) => s + i.grandTotalPaise);
    final outstanding =
        customerInvoices.fold(0, (s, i) => s + i.outstandingPaise);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Customer',
            onPressed: () => context.push('/customers/$customerId/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoCard(customer: customer),
          const SizedBox(height: 14),
          // Call / WhatsApp actions
          Row(children: [
            Expanded(
              child: _ActionBtn(
                icon: Icons.call_rounded,
                label: 'Call',
                color: AppColors.success,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${customer.mobile}…')),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionBtn(
                icon: Icons.chat_rounded,
                label: 'WhatsApp',
                color: const Color(0xFF25D366),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('Opening WhatsApp for ${customer.mobile}…')),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionBtn(
                icon: Icons.edit_outlined,
                label: 'Edit',
                color: AppColors.primary,
                onTap: () => context.push('/customers/$customerId/edit'),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          // Stats
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: 'Total Purchase',
                    value: money(totalPurchase),
                    color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    label: 'Invoices',
                    value: '${customerInvoices.length}',
                    color: AppColors.navy)),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    label: 'Outstanding',
                    value: money(outstanding),
                    color:
                        outstanding > 0 ? AppColors.error : AppColors.success)),
          ]),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Invoice History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              Text(
                '${customerInvoices.length} invoice${customerInvoices.length == 1 ? '' : 's'}',
                style:
                    const TextStyle(fontSize: 13, color: AppColors.textMedium),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (customerInvoices.isEmpty)
            _NoInvoicesPlaceholder()
          else
            ...customerInvoices.map((inv) => _InvoiceTile(invoice: inv)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 10, color: AppColors.textMedium)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.customer});
  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 12,
              offset: Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    customer.name.isNotEmpty
                        ? customer.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(customer.mobile,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textMedium)),
                  ],
                ),
              ),
              // Active / Inactive badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: customer.isActive
                      ? AppColors.successBg
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  customer.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: customer.isActive
                        ? AppColors.success
                        : AppColors.textMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 8),
          if (customer.email.isNotEmpty) ...[
            _InfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: customer.email),
            const SizedBox(height: 10),
          ],
          if (customer.address.isNotEmpty) ...[
            _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Address',
                value: customer.address),
            const SizedBox(height: 10),
          ],
          if (customer.gstin.isNotEmpty) ...[
            _InfoRow(
                icon: Icons.business_outlined,
                label: 'GSTIN',
                value: customer.gstin),
            const SizedBox(height: 10),
          ],
          _InfoRow(
              icon: Icons.map_outlined,
              label: 'State Code',
              value: customer.stateCode),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textLight),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(label,
              style:
                  const TextStyle(fontSize: 13, color: AppColors.textMedium)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({required this.invoice});
  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = _statusStyle(invoice.paymentStatus);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/invoices/${invoice.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_outlined,
                      color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice.invoiceNumber,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(invoice.grandTotalPaise),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(label,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: fg)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

(String, Color, Color) _statusStyle(PaymentStatus s) => switch (s) {
      PaymentStatus.paid => ('Paid', AppColors.successBg, AppColors.success),
      PaymentStatus.unpaid => (
          'Unpaid',
          const Color(0xFFFFEBEE),
          AppColors.error
        ),
      PaymentStatus.partPaid => (
          'Part Paid',
          const Color(0xFFFFF8E1),
          AppColors.warning
        ),
      PaymentStatus.draft => (
          'Draft',
          const Color(0xFFF3F4F6),
          AppColors.textMedium
        ),
    };

class _NoInvoicesPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 40, color: AppColors.textLight),
          SizedBox(height: 10),
          Text(
            'No invoices for this customer yet.',
            style: TextStyle(fontSize: 13, color: AppColors.textMedium),
          ),
        ],
      ),
    );
  }
}
