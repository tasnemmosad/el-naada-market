import '../entitites/employee_order.dart';
import '../repos/employee_repository.dart';

class GetEmployeeOrderDetails {
  final EmployeeRepository repository;

  GetEmployeeOrderDetails(this.repository);

  Future<EmployeeOrder> call(int orderId) {
    return repository.getOrderDetails(orderId);
  }
}