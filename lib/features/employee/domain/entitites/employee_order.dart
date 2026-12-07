
import 'employee_order_item.dart';

class EmployeeOrder {
  final int id;
  final int customerId;

  final String deliveryType;
  final String paymentMethod;
  final String? deliveryAddress;

  final double total;

  final String status;
  final String? paymentStatus;

  final DateTime createdAt;
  final DateTime updatedAt;

  final int createdBy;
  final int updatedBy;

  final List<EmployeeOrderItem> items;

  const EmployeeOrder({
    required this.id,
    required this.customerId,
    required this.deliveryType,
    required this.paymentMethod,
    this.deliveryAddress,
    required this.total,
    required this.status,
    this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
    this.items = const [],
  });
}
