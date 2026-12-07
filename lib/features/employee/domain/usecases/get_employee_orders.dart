

import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/repos/employee_repository.dart';

class GetEmployeeOrders {
  final EmployeeRepository repository;

  GetEmployeeOrders(this.repository);

  Future<List<EmployeeOrder>> call() {
    return repository.getOrders();
  }
}