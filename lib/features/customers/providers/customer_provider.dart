import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';

class CustomerNotifier extends Notifier<List<CustomerModel>> {
  int _nextId = 1;

  @override
  List<CustomerModel> build() => [];

  String _newId() => 'cust_${_nextId++}';

  /// Returns error message or null on success.
  String? addCustomer({
    required String name,
    required String mobile,
    String email = '',
    String address = '',
    String gstin = '',
    String stateCode = '33',
    bool isActive = true,
  }) {
    final trimName = name.trim();
    final trimMobile = mobile.trim();

    if (trimName.isEmpty) return 'Customer name is required.';
    if (trimMobile.isEmpty) return 'Mobile number is required.';
    if (!RegExp(r'^\d{10}$').hasMatch(trimMobile.replaceAll(' ', ''))) {
      return 'Enter a valid 10-digit mobile number.';
    }

    final duplicate = state.any(
      (c) =>
          c.mobile.replaceAll(' ', '') == trimMobile.replaceAll(' ', '') ||
          c.name.toLowerCase() == trimName.toLowerCase(),
    );
    if (duplicate) {
      return 'A customer with the same name or mobile already exists.';
    }

    state = [
      ...state,
      CustomerModel(
        id: _newId(),
        name: trimName,
        mobile: trimMobile,
        email: email.trim(),
        address: address.trim(),
        gstin: gstin.trim().toUpperCase(),
        stateCode: stateCode,
        isActive: isActive,
      ),
    ];
    return null;
  }

  /// Returns error message or null on success.
  String? updateCustomer(CustomerModel updated) {
    final trimName = updated.name.trim();
    final trimMobile = updated.mobile.trim();

    if (trimName.isEmpty) return 'Customer name is required.';
    if (trimMobile.isEmpty) return 'Mobile number is required.';
    if (!RegExp(r'^\d{10}$').hasMatch(trimMobile.replaceAll(' ', ''))) {
      return 'Enter a valid 10-digit mobile number.';
    }

    final duplicate = state.any(
      (c) =>
          c.id != updated.id &&
          (c.mobile.replaceAll(' ', '') == trimMobile.replaceAll(' ', '') ||
              c.name.toLowerCase() == trimName.toLowerCase()),
    );
    if (duplicate) {
      return 'A customer with the same name or mobile already exists.';
    }

    state = state
        .map((c) => c.id == updated.id
            ? updated.copyWith(
                name: trimName,
                mobile: trimMobile,
                gstin: updated.gstin.trim().toUpperCase(),
              )
            : c)
        .toList();
    return null;
  }

  void deleteCustomer(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

final customerProvider =
    NotifierProvider<CustomerNotifier, List<CustomerModel>>(
  CustomerNotifier.new,
);

// Selected customer for current billing session
class SelectedCustomerNotifier extends Notifier<CustomerModel?> {
  @override
  CustomerModel? build() => null;

  void select(CustomerModel? customer) => state = customer;
  void clear() => state = null;
}

final selectedCustomerProvider =
    NotifierProvider<SelectedCustomerNotifier, CustomerModel?>(
  SelectedCustomerNotifier.new,
);
