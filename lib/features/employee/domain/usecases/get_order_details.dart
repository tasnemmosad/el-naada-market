
import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/repos/employee_repository.dart';

class GetOrderDetails {
  final EmployeeRepository repository;

  GetOrderDetails(this.repository);

  Future<EmployeeOrder> call(int orderId) {
    return repository.getOrderDetails(orderId);
  }
}