import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/invoice_model.dart';

class InvoiceNotifier extends Notifier<List<InvoiceModel>> {
  int _nextInvoiceNumber = 1;
  final Set<String> _savedBillIds = {};

  @override
  List<InvoiceModel> build() => [];

  String _generateInvoiceNumber() {
    final now = DateTime.now();
    return 'INV-${now.year}-${_nextInvoiceNumber.toString().padLeft(4, '0')}';
  }

  String _newId() => 'inv_${DateTime.now().millisecondsSinceEpoch}';

  /// Returns the saved InvoiceModel or null if already saved (duplicate guard).
  InvoiceModel? saveInvoice(InvoiceModel invoice) {
    if (_savedBillIds.contains(invoice.id)) return null;

    final toSave = InvoiceModel(
      id: invoice.id.isEmpty ? _newId() : invoice.id,
      invoiceNumber: _generateInvoiceNumber(),
      date: invoice.date,
      customer: invoice.customer,
      customerName: invoice.customerName,
      customerMobile: invoice.customerMobile,
      items: invoice.items,
      subtotalPaise: invoice.subtotalPaise,
      discountPaise: invoice.discountPaise,
      taxPaise: invoice.taxPaise,
      grandTotalPaise: invoice.grandTotalPaise,
      paymentMethod: invoice.paymentMethod,
      isInterState: invoice.isInterState,
      paymentStatus: invoice.paymentStatus,
      paidPaise: invoice.paidPaise,
    );

    _savedBillIds.add(toSave.id);
    _nextInvoiceNumber++;
    state = [toSave, ...state];
    return toSave;
  }

  /// Save as draft (unpaid, no invoice number assigned yet).
  InvoiceModel? saveDraft(InvoiceModel invoice) {
    if (_savedBillIds.contains(invoice.id)) return null;

    final id = invoice.id.isEmpty ? _newId() : invoice.id;
    final draft = InvoiceModel(
      id: id,
      invoiceNumber: 'DRAFT-${_nextInvoiceNumber.toString().padLeft(4, '0')}',
      date: invoice.date,
      customer: invoice.customer,
      customerName: invoice.customerName,
      customerMobile: invoice.customerMobile,
      items: invoice.items,
      subtotalPaise: invoice.subtotalPaise,
      discountPaise: invoice.discountPaise,
      taxPaise: invoice.taxPaise,
      grandTotalPaise: invoice.grandTotalPaise,
      paymentMethod: invoice.paymentMethod,
      isInterState: invoice.isInterState,
      paymentStatus: PaymentStatus.draft,
      paidPaise: invoice.paidPaise,
    );

    _savedBillIds.add(id);
    _nextInvoiceNumber++;
    state = [draft, ...state];
    return draft;
  }

  void deleteInvoice(String id) {
    state = state.where((inv) => inv.id != id).toList();
    _savedBillIds.remove(id);
  }
}

final invoiceProvider =
    NotifierProvider<InvoiceNotifier, List<InvoiceModel>>(InvoiceNotifier.new);

// Search/filter state for invoice history
class InvoiceFilter {
  const InvoiceFilter({
    this.query = '',
    this.from,
    this.to,
    this.paymentStatus,
  });
  final String query;
  final DateTime? from;
  final DateTime? to;
  final PaymentStatus? paymentStatus; // null = All

  InvoiceFilter copyWith({
    String? query,
    DateTime? from,
    DateTime? to,
    PaymentStatus? paymentStatus,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearPaymentStatus = false,
  }) =>
      InvoiceFilter(
        query: query ?? this.query,
        from: clearFrom ? null : (from ?? this.from),
        to: clearTo ? null : (to ?? this.to),
        paymentStatus:
            clearPaymentStatus ? null : (paymentStatus ?? this.paymentStatus),
      );
}

class InvoiceFilterNotifier extends Notifier<InvoiceFilter> {
  @override
  InvoiceFilter build() => const InvoiceFilter();

  void setQuery(String q) => state = state.copyWith(query: q);

  void setDateRange(DateTime? from, DateTime? to) => state = state.copyWith(
        from: from,
        to: to,
        clearFrom: from == null,
        clearTo: to == null,
      );

  void setPaymentStatus(PaymentStatus? status) => state = state.copyWith(
        paymentStatus: status,
        clearPaymentStatus: status == null,
      );

  void clear() => state = const InvoiceFilter();
}

final invoiceFilterProvider =
    NotifierProvider<InvoiceFilterNotifier, InvoiceFilter>(
  InvoiceFilterNotifier.new,
);

final filteredInvoicesProvider = Provider<List<InvoiceModel>>((ref) {
  final invoices = ref.watch(invoiceProvider);
  final filter = ref.watch(invoiceFilterProvider);
  final q = filter.query.toLowerCase().trim();

  return invoices.where((inv) {
    final matchesQuery = q.isEmpty ||
        inv.invoiceNumber.toLowerCase().contains(q) ||
        inv.customerName.toLowerCase().contains(q) ||
        inv.customerMobile.contains(q);

    final matchesFrom = filter.from == null || !inv.date.isBefore(filter.from!);
    final matchesTo = filter.to == null ||
        !inv.date.isAfter(filter.to!.add(const Duration(days: 1)));

    final matchesStatus = filter.paymentStatus == null ||
        inv.paymentStatus == filter.paymentStatus;

    return matchesQuery && matchesFrom && matchesTo && matchesStatus;
  }).toList();
});
