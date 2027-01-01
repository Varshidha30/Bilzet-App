import 'package:flutter/foundation.dart';

@immutable
class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.name,
    required this.mobile,
    this.email = '',
    this.address = '',
    this.gstin = '',
    this.stateCode = '33',
    this.isActive = true,
  });

  final String id;
  final String name;
  final String mobile;
  final String email;
  final String address;
  final String gstin;
  final String stateCode;
  final bool isActive;

  CustomerModel copyWith({
    String? id,
    String? name,
    String? mobile,
    String? email,
    String? address,
    String? gstin,
    String? stateCode,
    bool? isActive,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      stateCode: stateCode ?? this.stateCode,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CustomerModel(id: $id, name: $name, mobile: $mobile)';
}
