
import 'employee_order_item.dart';

class UpdateOrderItemsResult {
  final int orderId;
  final double total;
  final List<EmployeeOrderItem> items;

  const UpdateOrderItemsResult({
    required this.orderId,
    required this.total,
    required this.items,
  });
}
