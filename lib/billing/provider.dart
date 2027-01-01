import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import '../features/customers/models/customer_model.dart';

/// Extended bill state that also carries the selected CustomerModel.
class BillState {
  const BillState({
    this.bill = const Bill(),
    this.selectedCustomer,
    this.paymentMethod = 'Cash',
  });

  final Bill bill;
  final CustomerModel? selectedCustomer;
  final String paymentMethod;

  BillState copyWith({
    Bill? bill,
    CustomerModel? selectedCustomer,
    bool clearCustomer = false,
    String? paymentMethod,
  }) {
    return BillState(
      bill: bill ?? this.bill,
      selectedCustomer:
          clearCustomer ? null : (selectedCustomer ?? this.selectedCustomer),
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class BillNotifier extends Notifier<Bill> {
  @override
  Bill build() => const Bill();

  void setCustomer(Customer c) => state = Bill(customer: c, items: state.items);

  /// Zero or less removes the item. New items go to the end.
  void setQty(Product p, int qty) {
    final items = [...state.items];
    final at = items.indexWhere((i) => i.product.id == p.id);
    if (qty <= 0) {
      if (at >= 0) items.removeAt(at);
    } else if (at >= 0) {
      items[at] = BillItem(p, qty);
    } else {
      items.add(BillItem(p, qty));
    }
    state = Bill(customer: state.customer, items: items);
  }

  void clear() => state = const Bill();
}

final billProvider = NotifierProvider<BillNotifier, Bill>(BillNotifier.new);

// Extended state provider that holds CustomerModel + payment method
class ExtendedBillNotifier extends Notifier<BillState> {
  @override
  BillState build() => const BillState();

  void setCustomerModel(CustomerModel? customer) {
    final bill = state.bill;
    if (customer == null) {
      // Walk-in
      state = state.copyWith(
        bill: Bill(customer: null, items: bill.items),
        clearCustomer: true,
      );
    } else {
      state = state.copyWith(
        bill: Bill(
          customer:
              Customer(customer.name, customer.mobile, customer.stateCode),
          items: bill.items,
        ),
        selectedCustomer: customer,
      );
    }
  }

  void setQty(Product p, int qty) {
    final items = [...state.bill.items];
    final at = items.indexWhere((i) => i.product.id == p.id);
    if (qty <= 0) {
      if (at >= 0) items.removeAt(at);
    } else if (at >= 0) {
      items[at] = BillItem(p, qty);
    } else {
      items.add(BillItem(p, qty));
    }
    state = state.copyWith(
      bill: Bill(customer: state.bill.customer, items: items),
    );
  }

  void setPaymentMethod(String method) =>
      state = state.copyWith(paymentMethod: method);

  void clear() => state = const BillState();
}

final extendedBillProvider = NotifierProvider<ExtendedBillNotifier, BillState>(
  ExtendedBillNotifier.new,
);
