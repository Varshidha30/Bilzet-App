import 'package:bilzet/billing/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const item = BillItem(Product('a', 'A', 10010, 5), 1);

  test('same state splits GST', () {
    const b = Bill(items: [item]);
    expect([b.gst, b.cgst, b.sgst, b.total], [501, 250, 251, 10511]);
  });

  test('other state uses IGST', () {
    const b = Bill(customer: Customer('K', '1', '32'), items: [item]);
    expect([b.igst, b.cgst, b.sgst], [501, 0, 0]);
  });

  test('Indian number format', () {
    expect(money(123456789), '₹12,34,567.89');
  });
}
