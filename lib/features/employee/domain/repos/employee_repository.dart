

import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/entitites/update_order_items_result.dart';

abstract class EmployeeRepository {
  Future<List<EmployeeOrder>> getOrders();

  Future<EmployeeOrder> getOrderDetails(int orderId);

  Future<UpdateOrderItemsResult> updateOrderItems({
    required int orderId,
    required List<Map<String, dynamic>> items,
  });

  Future<String> updateOrderStatus({
    required int orderId,
    required String status,
  });
}
