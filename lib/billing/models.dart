/// All money is in paise (int). Prices exclude GST.
const sellerStateCode = '33'; // Tamil Nadu

class Customer {
  const Customer(this.name, this.phone, this.stateCode);
  final String name, phone, stateCode;
}

class Product {
  const Product(this.id, this.name, this.price, this.gstRate);
  final String id, name;
  final int price, gstRate;
}

class BillItem {
  const BillItem(this.product, this.qty);
  final Product product;
  final int qty;
  int get amount => product.price * qty;
  int get tax => (amount * product.gstRate + 50) ~/ 100; // nearest paisa
}

class Bill {
  const Bill({this.customer, this.items = const []});
  final Customer? customer;
  final List<BillItem> items;

  bool get interState =>
      customer != null && customer!.stateCode != sellerStateCode;
  int get subtotal => items.fold(0, (s, i) => s + i.amount);
  int get gst => items.fold(0, (s, i) => s + i.tax);
  int get cgst => interState ? 0 : gst ~/ 2;
  int get sgst => interState ? 0 : gst - cgst;
  int get igst => interState ? gst : 0;
  int get total => subtotal + gst;
  int qtyOf(String id) =>
      items.where((i) => i.product.id == id).fold(0, (s, i) => s + i.qty);
}

/// 123456789 -> ₹12,34,567.89
String money(int paise) {
  var r = (paise ~/ 100).toString();
  if (r.length > 3) {
    final head = r
        .substring(0, r.length - 3)
        .replaceAllMapped(RegExp(r'\B(?=(\d{2})+$)'), (_) => ',');
    r = '$head,${r.substring(r.length - 3)}';
  }
  return '₹$r.${(paise % 100).toString().padLeft(2, '0')}';
}

// Sample data. Check GST rates before real use.
const customers = [
  Customer('Ramesh Traders', '98765 43210', '33'),
  Customer('Lakshmi Stores', '98420 76543', '33'),
  Customer('Siva Supermarket', '97916 23456', '33'),
  Customer('Kerala Mart (other state)', '96554 32109', '32'),
];

const products = [
  Product('atta', 'Aashirvaad Atta 5 kg', 28500, 5),
  Product('oil', 'Sundrop Oil 1 L', 14500, 5),
  Product('salt', 'Tata Salt 1 kg', 2400, 0),
  Product('milk', 'Aavin Milk 500 ml', 2700, 0),
  Product('powder', 'Detergent Powder 1 kg', 12000, 18),
];
