

import 'package:el_nada_market/features/employee/domain/entitites/update_order_items_result.dart';
import 'package:el_nada_market/features/employee/domain/repos/employee_repository.dart';

class UpdateOrderItems {
  final EmployeeRepository repository;

  UpdateOrderItems(this.repository);

  Future<UpdateOrderItemsResult> call({
    required int orderId,
    required List<Map<String, dynamic>> items,
  }) {
    return repository.updateOrderItems(
      orderId: orderId,
      items: items,
    );
  }
}
