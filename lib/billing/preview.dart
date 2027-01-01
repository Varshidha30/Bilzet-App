import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';
import 'models.dart';
import 'provider.dart';
import 'totals.dart';
import '../core/theme/app_colors.dart';
import '../features/invoices/models/invoice_model.dart';
import '../features/invoices/providers/invoice_provider.dart';

class InvoicePreview extends ConsumerStatefulWidget {
  const InvoicePreview({super.key});

  @override
  ConsumerState<InvoicePreview> createState() => _InvoicePreviewState();
}

class _InvoicePreviewState extends ConsumerState<InvoicePreview> {
  bool _saving = false;
  bool _saved = false;
  String? _savedInvoiceNumber;
  String? _savedInvoiceId;
  PaymentStatus _paymentStatus = PaymentStatus.paid;

  InvoiceModel _buildDraft(BillState extState) {
    final bill = extState.bill;
    final customer = extState.selectedCustomer;
    final now = DateTime.now();
    return InvoiceModel(
      id: 'bill_${now.millisecondsSinceEpoch}',
      invoiceNumber: '',
      date: now,
      customer: customer,
      customerName: customer?.name ?? bill.customer?.name ?? 'Walk-in Customer',
      customerMobile: customer?.mobile ?? bill.customer?.phone ?? '',
      items: bill.items
          .map((item) => InvoiceItem(
                productId: item.product.id,
                productName: item.product.name,
                unitPricePaise: item.product.price,
                qty: item.qty,
                gstRate: item.product.gstRate,
              ))
          .toList(),
      subtotalPaise: bill.subtotal,
      taxPaise: bill.gst,
      grandTotalPaise: bill.total,
      paymentMethod: extState.paymentMethod,
      isInterState: bill.interState,
      paymentStatus: _paymentStatus,
    );
  }

  Future<void> _save({bool draft = false}) async {
    if (_saving || _saved) return;
    setState(() => _saving = true);

    final extState = ref.read(extendedBillProvider);
    final invoiceNotifier = ref.read(invoiceProvider.notifier);

    final invoice = _buildDraft(extState);
    final saved = draft
        ? invoiceNotifier.saveDraft(invoice)
        : invoiceNotifier.saveInvoice(invoice);

    setState(() {
      _saving = false;
      if (saved != null) {
        _saved = true;
        _savedInvoiceNumber = saved.invoiceNumber;
        _savedInvoiceId = saved.id;
      }
    });

    if (!mounted) return;

    if (saved != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(draft
              ? 'Draft ${saved.invoiceNumber} saved!'
              : 'Invoice ${saved.invoiceNumber} saved!'),
          backgroundColor: draft ? AppColors.warning : AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Already saved.'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final extState = ref.watch(extendedBillProvider);
    final bill = extState.bill;
    final customer = extState.selectedCustomer;
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Invoice Preview')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sri Murugan Stores',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text('Pudukkottai, Tamil Nadu',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMedium)),
                    ],
                  ),
                  if (_saved) _statusBadge(_paymentStatus),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Date: ${now.day}/${now.month}/${now.year}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textMedium),
              ),
              if (_savedInvoiceNumber != null) ...[
                const SizedBox(height: 2),
                Text(
                  'Invoice: $_savedInvoiceNumber',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMedium),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Bill to: ${customer?.name ?? bill.customer?.name ?? 'Walk-in Customer'}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if ((customer?.mobile ?? bill.customer?.phone ?? '').isNotEmpty)
                Text(
                  customer?.mobile ?? bill.customer?.phone ?? '',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMedium),
                ),
              if (customer?.address.isNotEmpty == true)
                Text(
                  customer!.address,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMedium),
                ),
              const Divider(height: 20),
              for (final i in bill.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    Expanded(child: Text('${i.product.name} × ${i.qty}')),
                    Text(money(i.amount)),
                  ]),
                ),
              const Divider(height: 16),
              Totals(bill),
              const SizedBox(height: 12),
              // Payment method
              _PaymentMethodSelector(
                value: extState.paymentMethod,
                onChanged: _saved
                    ? null
                    : (v) => ref
                        .read(extendedBillProvider.notifier)
                        .setPaymentMethod(v ?? 'Cash'),
              ),
              if (!_saved) ...[
                const SizedBox(height: 12),
                // Payment status selector
                _PaymentStatusSelector(
                  value: _paymentStatus,
                  onChanged: (v) => setState(() => _paymentStatus = v),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 16),
        if (!_saved) ...[
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saving ? null : () => _save(draft: true),
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Save Draft'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                'Save Invoice',
                onPressed: _saving ? null : () => _save(),
              ),
            ),
          ]),
        ],
        if (_saving)
          const Center(
              child: Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          )),
        const SizedBox(height: 10),
        if (_saved && _savedInvoiceId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/invoices/$_savedInvoiceId'),
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('View Invoice'),
          ),
        const SizedBox(height: 10),
        AppButton('Start New Bill', onPressed: () {
          ref.read(extendedBillProvider.notifier).clear();
          ref.read(billProvider.notifier).clear();
          context.go('/dashboard');
        }),
      ]),
    );
  }
}

Widget _statusBadge(PaymentStatus status) {
  final (label, bg, fg) = switch (status) {
    PaymentStatus.paid => ('PAID', AppColors.successBg, AppColors.success),
    PaymentStatus.unpaid => (
        'UNPAID',
        const Color(0xFFFFEBEE),
        AppColors.error
      ),
    PaymentStatus.partPaid => (
        'PART PAID',
        const Color(0xFFFFF8E1),
        AppColors.warning
      ),
    PaymentStatus.draft => (
        'DRAFT',
        const Color(0xFFF3F4F6),
        AppColors.textMedium
      ),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(label,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: fg,
            letterSpacing: 0.5)),
  );
}

class _PaymentStatusSelector extends StatelessWidget {
  const _PaymentStatusSelector({required this.value, required this.onChanged});
  final PaymentStatus value;
  final ValueChanged<PaymentStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Status',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark)),
        const SizedBox(height: 8),
        Row(
          children: [
            _chip('Paid', PaymentStatus.paid, value, onChanged,
                AppColors.success),
            const SizedBox(width: 8),
            _chip('Unpaid', PaymentStatus.unpaid, value, onChanged,
                AppColors.error),
            const SizedBox(width: 8),
            _chip('Part Paid', PaymentStatus.partPaid, value, onChanged,
                AppColors.warning),
          ],
        ),
      ],
    );
  }

  Widget _chip(String label, PaymentStatus s, PaymentStatus current,
      ValueChanged<PaymentStatus> onChanged, Color color) {
    final selected = s == current;
    return GestureDetector(
      onTap: () => onChanged(s),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : const Color(0xFFE2E8F0)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? color : AppColors.textMedium)),
      ),
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String?>? onChanged;

  static const _methods = ['Cash', 'UPI', 'Card', 'Net Banking', 'Credit'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Payment: ',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark),
        ),
        Expanded(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            onChanged: onChanged,
            items: _methods
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
          ),
        ),
      ],
    );
  }
}
