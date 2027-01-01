import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../models/invoice_model.dart';
import '../providers/invoice_provider.dart';
import '../../../billing/models.dart' show money;

class InvoiceHistoryScreen extends ConsumerStatefulWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  ConsumerState<InvoiceHistoryScreen> createState() =>
      _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends ConsumerState<InvoiceHistoryScreen> {
  final _searchCtrl = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFrom) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? (_fromDate ?? now) : (_toDate ?? now),
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked == null) return;
    final filter = ref.read(invoiceFilterProvider.notifier);
    if (isFrom) {
      setState(() => _fromDate = picked);
      filter.setDateRange(picked, _toDate);
    } else {
      setState(() => _toDate = picked);
      filter.setDateRange(_fromDate, picked);
    }
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _fromDate = null;
      _toDate = null;
    });
    ref.read(invoiceFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(filteredInvoicesProvider);
    final filterState = ref.watch(invoiceFilterProvider);
    final hasFilter = _fromDate != null ||
        _toDate != null ||
        _searchCtrl.text.isNotEmpty ||
        filterState.paymentStatus != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Invoice History'),
        actions: [
          if (hasFilter)
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  ref.read(invoiceFilterProvider.notifier).setQuery(v),
              decoration: InputDecoration(
                hintText: 'Search by invoice # or customer',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textLight),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(invoiceFilterProvider.notifier).setQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Payment status chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              children: [
                _StatusChip(
                  label: 'All',
                  selected: filterState.paymentStatus == null,
                  color: AppColors.primary,
                  onTap: () => ref
                      .read(invoiceFilterProvider.notifier)
                      .setPaymentStatus(null),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Paid',
                  selected: filterState.paymentStatus == PaymentStatus.paid,
                  color: AppColors.success,
                  onTap: () => ref
                      .read(invoiceFilterProvider.notifier)
                      .setPaymentStatus(PaymentStatus.paid),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Unpaid',
                  selected: filterState.paymentStatus == PaymentStatus.unpaid,
                  color: AppColors.error,
                  onTap: () => ref
                      .read(invoiceFilterProvider.notifier)
                      .setPaymentStatus(PaymentStatus.unpaid),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Part Paid',
                  selected: filterState.paymentStatus == PaymentStatus.partPaid,
                  color: AppColors.warning,
                  onTap: () => ref
                      .read(invoiceFilterProvider.notifier)
                      .setPaymentStatus(PaymentStatus.partPaid),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Draft',
                  selected: filterState.paymentStatus == PaymentStatus.draft,
                  color: AppColors.textMedium,
                  onTap: () => ref
                      .read(invoiceFilterProvider.notifier)
                      .setPaymentStatus(PaymentStatus.draft),
                ),
              ],
            ),
          ),
          // Date range
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _DateChip(
                    label: _fromDate != null
                        ? 'From: ${_fromDate!.day}/${_fromDate!.month}/${_fromDate!.year}'
                        : 'From date',
                    icon: Icons.calendar_today_outlined,
                    active: _fromDate != null,
                    onTap: () => _pickDate(true),
                    onClear: _fromDate != null
                        ? () {
                            setState(() => _fromDate = null);
                            ref
                                .read(invoiceFilterProvider.notifier)
                                .setDateRange(null, _toDate);
                          }
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DateChip(
                    label: _toDate != null
                        ? 'To: ${_toDate!.day}/${_toDate!.month}/${_toDate!.year}'
                        : 'To date',
                    icon: Icons.calendar_today_outlined,
                    active: _toDate != null,
                    onTap: () => _pickDate(false),
                    onClear: _toDate != null
                        ? () {
                            setState(() => _toDate = null);
                            ref
                                .read(invoiceFilterProvider.notifier)
                                .setDateRange(_fromDate, null);
                          }
                        : null,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: invoices.isEmpty
                ? _EmptyState(hasFilter: hasFilter)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: invoices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) =>
                        _InvoiceTile(invoice: invoices[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textMedium,
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.onClear,
  });
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 14,
                color: active ? AppColors.primary : AppColors.textLight),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: active ? AppColors.primary : AppColors.textMedium,
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child:
                    const Icon(Icons.close, size: 14, color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({required this.invoice});
  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = _statusStyle(invoice.paymentStatus);
    return Material(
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
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoice.invoiceNumber,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMedium,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      invoice.customerName,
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
                          fontSize: 11, color: AppColors.textLight),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ],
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilter});
  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              size: 64,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter ? 'No invoices match' : 'No invoices yet',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilter
                  ? 'Try clearing the filters.'
                  : 'Save a completed invoice to see it here.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.textMedium),
            ),
          ],
        ),
      ),
    );
  }
}
