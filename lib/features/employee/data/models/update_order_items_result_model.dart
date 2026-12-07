
import 'package:el_nada_market/features/employee/domain/entitites/update_order_items_result.dart';

import 'employee_order_item_model.dart';

class UpdateOrderItemsResultModel
    extends UpdateOrderItemsResult {
  const UpdateOrderItemsResultModel({
    required super.orderId,
    required super.total,
    required super.items,
  });

  factory UpdateOrderItemsResultModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'];

    if (rawItems is! List) {
      throw const FormatException(
        'Invalid updated order items',
      );
    }

    return UpdateOrderItemsResultModel(
      orderId: _toInt(json['id']),
      total: _toDouble(json['total']),
      items: rawItems.map((item) {
        if (item is! Map) {
          throw const FormatException(
            'Invalid order item',
          );
        }

        return EmployeeOrderItemModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;

    final result = int.tryParse(value.toString());

    if (result == null) {
      throw FormatException(
        'Invalid integer: $value',
      );
    }

    return result;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    final result = double.tryParse(value.toString());

    if (result == null) {
      throw FormatException(
        'Invalid number: $value',
      );
    }

    return result;
  }
}
