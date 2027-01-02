import 'package:flutter/foundation.dart';

enum ExpenseCategory {
  rent,
  electricity,
  salary,
  transport,
  maintenance,
  internetMobile,
  officeSupplies,
  marketing,
  other,
}

extension ExpenseCategoryExt on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.rent:
        return 'Rent';
      case ExpenseCategory.electricity:
        return 'Electricity';
      case ExpenseCategory.salary:
        return 'Salary';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.maintenance:
        return 'Maintenance';
      case ExpenseCategory.internetMobile:
        return 'Internet & Mobile';
      case ExpenseCategory.officeSupplies:
        return 'Office Supplies';
      case ExpenseCategory.marketing:
        return 'Marketing';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategory.rent:
        return '🏠';
      case ExpenseCategory.electricity:
        return '⚡';
      case ExpenseCategory.salary:
        return '👥';
      case ExpenseCategory.transport:
        return '🚚';
      case ExpenseCategory.maintenance:
        return '🔧';
      case ExpenseCategory.internetMobile:
        return '📶';
      case ExpenseCategory.officeSupplies:
        return '📦';
      case ExpenseCategory.marketing:
        return '📢';
      case ExpenseCategory.other:
        return '•••';
    }
  }
}

enum ExpensePaymentMethod { cash, upi, bank }

extension ExpensePaymentMethodExt on ExpensePaymentMethod {
  String get label {
    switch (this) {
      case ExpensePaymentMethod.cash:
        return 'Cash';
      case ExpensePaymentMethod.upi:
        return 'UPI';
      case ExpensePaymentMethod.bank:
        return 'Bank';
    }
  }
}

@immutable
class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amountPaise,
    required this.date,
    required this.paymentMethod,
    this.referenceNo = '',
    this.notes = '',
  });

  final String id;
  final String title;
  final ExpenseCategory category;
  final int amountPaise; // stored in paise to avoid float issues
  final DateTime date;
  final ExpensePaymentMethod paymentMethod;
  final String referenceNo;
  final String notes;

  double get amountRupees => amountPaise / 100;

  ExpenseModel copyWith({
    String? id,
    String? title,
    ExpenseCategory? category,
    int? amountPaise,
    DateTime? date,
    ExpensePaymentMethod? paymentMethod,
    String? referenceNo,
    String? notes,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amountPaise: amountPaise ?? this.amountPaise,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNo: referenceNo ?? this.referenceNo,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
