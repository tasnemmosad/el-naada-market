
import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';


import 'employee_order_item_model.dart';

class EmployeeOrderModel extends EmployeeOrder {
  const EmployeeOrderModel({
    required super.id,
    required super.customerId,
    required super.deliveryType,
    required super.paymentMethod,
    super.deliveryAddress,
    required super.total,
    required super.status,
    super.paymentStatus,
    required super.createdAt,
    required super.updatedAt,
    required super.createdBy,
    required super.updatedBy,
    super.items = const [],
  });

  factory EmployeeOrderModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'];

    return EmployeeOrderModel(
      id: _toInt(json['id']),
      customerId: _toInt(json['customer_id']),
      deliveryType: json['delivery_type']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      deliveryAddress: json['delivery_address']?.toString(),
      total: _toDouble(json['total']),
      status: json['status']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString(),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      createdBy: _toInt(json['created_by']),
      updatedBy: _toInt(json['updated_by']),
      items: rawItems is List
          ? rawItems.map((item) {
              if (item is! Map) {
                throw const FormatException(
                  'Invalid order item format',
                );
              }

              return EmployeeOrderItemModel.fromJson(
                Map<String, dynamic>.from(item),
              );
            }).toList()
          : const [],
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;

    final result = int.tryParse(value.toString());

    if (result == null) {
      throw FormatException('Invalid integer value: $value');
    }

    return result;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    final result = double.tryParse(value.toString());

    if (result == null) {
      throw FormatException('Invalid number value: $value');
    }

    return result;
  }

  static DateTime _toDateTime(dynamic value) {
    final result = DateTime.tryParse(value?.toString() ?? '');

    if (result == null) {
      throw FormatException('Invalid date value: $value');
    }

    return result;
  }
}
