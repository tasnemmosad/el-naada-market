
import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/entitites/update_order_items_result.dart';
import 'package:el_nada_market/features/employee/domain/repos/employee_repository.dart';


import '../data_sources/employee_remote_data_source.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final EmployeeRemoteDataSource remoteDataSource;

  EmployeeRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<EmployeeOrder>> getOrders() {
    return remoteDataSource.getOrders();
  }

  @override
  Future<EmployeeOrder> getOrderDetails(int orderId) {
    return remoteDataSource.getOrderDetails(orderId);
  }

 
@override
Future<UpdateOrderItemsResult> updateOrderItems({
  required int orderId,
  required List<Map<String, dynamic>> items,
}) {
  return remoteDataSource.updateOrderItems(
    orderId: orderId,
    items: items,
  );
}


  @override
  Future<String> updateOrderStatus({
    required int orderId,
    required String status,
  }) {
    return remoteDataSource.updateOrderStatus(
      orderId: orderId,
      status: status,
    );
  }
}
