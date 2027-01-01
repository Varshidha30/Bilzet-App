import 'package:flutter/foundation.dart';
import '../../customers/models/customer_model.dart';

enum PaymentStatus { paid, unpaid, partPaid, draft }

@immutable
class InvoiceItem {
  const InvoiceItem({
    required this.productId,
    required this.productName,
    required this.unitPricePaise,
    required this.qty,
    required this.gstRate,
  });

  final String productId;
  final String productName;
  final int unitPricePaise;
  final int qty;
  final int gstRate; // percentage, e.g. 5, 12, 18

  int get amountPaise => unitPricePaise * qty;
  int get taxPaise => (amountPaise * gstRate + 50) ~/ 100;
  int get totalPaise => amountPaise + taxPaise;
}

@immutable
class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.date,
    this.customer,
    this.customerName = 'Walk-in Customer',
    this.customerMobile = '',
    required this.items,
    required this.subtotalPaise,
    this.discountPaise = 0,
    required this.taxPaise,
    required this.grandTotalPaise,
    this.paymentMethod = 'Cash',
    this.isInterState = false,
    this.paymentStatus = PaymentStatus.paid,
    this.paidPaise,
  });

  final String id;
  final String invoiceNumber;
  final DateTime date;
  final CustomerModel? customer;
  final String customerName;
  final String customerMobile;
  final List<InvoiceItem> items;
  final int subtotalPaise;
  final int discountPaise;
  final int taxPaise;
  final int grandTotalPaise;
  final String paymentMethod;
  final bool isInterState;
  final PaymentStatus paymentStatus;
  final int? paidPaise; // for partPaid

  int get outstandingPaise {
    if (paymentStatus == PaymentStatus.paid) return 0;
    if (paymentStatus == PaymentStatus.unpaid) return grandTotalPaise;
    if (paymentStatus == PaymentStatus.partPaid) {
      return grandTotalPaise - (paidPaise ?? 0);
    }
    return 0;
  }

  int get cgstPaise => isInterState ? 0 : taxPaise ~/ 2;
  int get sgstPaise => isInterState ? 0 : taxPaise - cgstPaise;
  int get igstPaise => isInterState ? taxPaise : 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
