

import 'package:el_nada_market/features/employee/domain/repos/employee_repository.dart';

class UpdateOrderStatus {
  final EmployeeRepository repository;

  UpdateOrderStatus(this.repository);

  Future<String> call({
    required int orderId,
    required String status,
  }) {
    return repository.updateOrderStatus(
      orderId: orderId,
      status: status,
    );
  }
}