

import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/entitites/update_order_items_result.dart';

sealed class EmployeeState {
  const EmployeeState();
}

class EmployeeInitial extends EmployeeState {
  const EmployeeInitial();
}

class EmployeeOrdersLoading extends EmployeeState {
  const EmployeeOrdersLoading();
}

class EmployeeOrdersLoaded extends EmployeeState {
  final List<EmployeeOrder> orders;

  const EmployeeOrdersLoaded(this.orders);
}

class EmployeeOrderDetailsLoading extends EmployeeState {
  const EmployeeOrderDetailsLoading();
}

class EmployeeOrderDetailsLoaded extends EmployeeState {
  final EmployeeOrder order;

  const EmployeeOrderDetailsLoaded(this.order);
}

class EmployeeUpdating extends EmployeeState {
  const EmployeeUpdating();
}

class EmployeeUpdated extends EmployeeState {
  final UpdateOrderItemsResult result;
  final String message;

  const EmployeeUpdated({
    required this.result,
    required this.message,
  });
}

class EmployeeStatusUpdated extends EmployeeState {
  final String status;
  final String message;

  const EmployeeStatusUpdated({
    required this.status,
    required this.message,
  });
}

class EmployeeError extends EmployeeState {
  final String message;

  const EmployeeError(this.message);
}
