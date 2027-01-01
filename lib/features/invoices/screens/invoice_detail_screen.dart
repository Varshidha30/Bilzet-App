import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../../../billing/models.dart' show money;

class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(invoiceProvider);
    final invoice = invoices.where((inv) => inv.id == invoiceId).firstOrNull;

    if (invoice == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice')),
        body: const Center(child: Text('Invoice not found.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(invoice.invoiceNumber)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InvoiceHeaderCard(invoice: invoice),
          const SizedBox(height: 16),
          _ItemsCard(invoice: invoice),
          const SizedBox(height: 16),
          _TotalsCard(invoice: invoice),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _InvoiceHeaderCard extends StatelessWidget {
  const _InvoiceHeaderCard({required this.invoice});
  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = _statusStyle(invoice.paymentStatus);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sri Murugan Stores',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const Text(
            'Pudukkottai, Tamil Nadu',
            style: TextStyle(fontSize: 12, color: AppColors.textMedium),
          ),
          const Divider(height: 24),
          _Row2('Invoice No', invoice.invoiceNumber),
          const SizedBox(height: 8),
          _Row2(
            'Date',
            '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
          ),
          const SizedBox(height: 8),
          _Row2('Payment', invoice.paymentMethod),
          const Divider(height: 24),
          const Text(
            'Bill To',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMedium,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            invoice.customerName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          if (invoice.customerMobile.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              invoice.customerMobile,
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
            ),
          ],
          if (invoice.customer?.address.isNotEmpty == true) ...[
            const SizedBox(height: 2),
            Text(
              invoice.customer!.address,
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
            ),
          ],
          if (invoice.customer?.gstin.isNotEmpty == true) ...[
            const SizedBox(height: 2),
            Text(
              'GSTIN: ${invoice.customer!.gstin}',
              style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.invoice});
  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Items',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                  flex: 4,
                  child: Text('Product',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium))),
              Expanded(
                  flex: 1,
                  child: Text('Qty',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium))),
              Expanded(
                  flex: 2,
                  child: Text('Price',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium))),
              Expanded(
                  flex: 2,
                  child: Text('Total',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium))),
            ],
          ),
          const Divider(height: 16),
          ...invoice.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (item.gstRate > 0)
                            Text(
                              'GST ${item.gstRate}%',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textLight),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.qty}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textDark),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        money(item.unitPricePaise),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textDark),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        money(item.amountPaise),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.invoice});
  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          _TRow('Subtotal', money(invoice.subtotalPaise)),
          if (invoice.discountPaise > 0)
            _TRow('Discount', '- ${money(invoice.discountPaise)}',
                color: AppColors.success),
          if (invoice.isInterState)
            _TRow('IGST', money(invoice.igstPaise))
          else ...[
            _TRow('CGST', money(invoice.cgstPaise)),
            _TRow('SGST', money(invoice.sgstPaise)),
          ],
          const Divider(height: 16),
          _TRow(
            'Grand Total',
            money(invoice.grandTotalPaise),
            bold: true,
            large: true,
          ),
          if (invoice.outstandingPaise > 0) ...[
            const SizedBox(height: 4),
            _TRow(
              'Outstanding',
              money(invoice.outstandingPaise),
              color: AppColors.error,
            ),
          ],
        ],
      ),
    );
  }
}

class _TRow extends StatelessWidget {
  const _TRow(this.label, this.value,
      {this.bold = false, this.large = false, this.color});
  final String label, value;
  final bool bold, large;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
      fontSize: large ? 16 : 14,
      color: color ?? (bold ? AppColors.navy : AppColors.textDark),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _Row2 extends StatelessWidget {
  const _Row2(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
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

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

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
      padding: const EdgeInsets.all(16),
      child: child,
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
