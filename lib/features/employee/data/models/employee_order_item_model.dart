
import 'package:el_nada_market/features/employee/domain/entitites/employee_order_item.dart';



class EmployeeOrderItemModel extends EmployeeOrderItem {
  const EmployeeOrderItemModel({
    required super.id,
    required super.productId,
    required super.priceId,
    required super.productName,
    required super.unitPrice,
    required super.quantity,
    required super.subtotal,
  });

  factory EmployeeOrderItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return EmployeeOrderItemModel(
      id: _toInt(json['id']),
      productId: _toInt(json['product_id']),
      priceId: _toInt(json['price_id']),
      productName: json['product_name']?.toString() ?? '',
      unitPrice: _toDouble(json['unit_price']),
      quantity: _toDouble(json['quantity']),
      subtotal: _toDouble(json['subtotal']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
