import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';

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
