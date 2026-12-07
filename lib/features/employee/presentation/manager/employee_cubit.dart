import 'package:dio/dio.dart';
import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/usecases/get_employee_order_details.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/features/employee/domain/usecases/get_employee_orders.dart';

import 'package:el_nada_market/features/employee/domain/usecases/update_order_items.dart';
import 'package:el_nada_market/features/employee/domain/usecases/update_order_status.dart';

import 'employee_state.dart';

class EmployeeCubit extends Cubit<EmployeeState> {
  final GetEmployeeOrders getEmployeeOrders;
  final GetEmployeeOrderDetails getEmployeeOrderDetails;
  final UpdateOrderItems updateOrderItemsUseCase;
  final UpdateOrderStatus updateOrderStatusUseCase;

  EmployeeCubit({
    required this.getEmployeeOrders,
    required this.getEmployeeOrderDetails,
    required this.updateOrderItemsUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(const EmployeeInitial());

  bool _isUpdating = false;

  static const Map<String, String> _statusTransitions = {
    'new': 'processing',
    'processing': 'out_for_delivery',
    'out_for_delivery': 'delivered',
  };

  // GET ALL ORDERS

  Future<void> loadOrders() async {
    if (isClosed) return;

    emit(const EmployeeOrdersLoading());

    try {
      final orders = await getEmployeeOrders();

      if (isClosed) return;

      emit(EmployeeOrdersLoaded(List<EmployeeOrder>.unmodifiable(orders)));
    } catch (error) {
      if (isClosed) return;

      emit(EmployeeError(_getErrorMessage(error)));
    }
  }

  // REFRESH ORDERS

  Future<void> refreshOrders() async {
    await loadOrders();
  }

  // GET ORDER DETAILS

  Future<void> loadOrderDetails(int orderId) async {
    if (isClosed) return;

    emit(const EmployeeOrderDetailsLoading());

    try {
      final order = await getEmployeeOrderDetails(orderId);

      if (isClosed) return;

      emit(EmployeeOrderDetailsLoaded(order));
    } catch (error) {
      if (isClosed) return;

      emit(EmployeeError(_getErrorMessage(error)));
    }
  }

  // UPDATE ORDER ITEMS

  Future<void> updateOrderItems({
    required int orderId,
    required List<Map<String, dynamic>> items,
  }) async {
    if (_isUpdating || isClosed) return;

    if (items.isEmpty) {
      emit(const EmployeeError('يجب أن يحتوي الطلب على منتج واحد على الأقل'));
      return;
    }

    for (final item in items) {
      final productId = int.tryParse(item['product_id']?.toString() ?? '');

      final quantity = double.tryParse(item['quantity']?.toString() ?? '');

      if (productId == null ||
          productId <= 0 ||
          quantity == null ||
          !quantity.isFinite ||
          quantity <= 0) {
        emit(const EmployeeError('تأكدي من صحة المنتجات والكميات'));
        return;
      }
    }

    _isUpdating = true;
    emit(const EmployeeUpdating());

    try {
      final result = await updateOrderItemsUseCase(
        orderId: orderId,
        items: items,
      );

      if (isClosed) return;

      emit(
        EmployeeUpdated(
          result: result,
          message: 'تم تعديل المنتجات والكميات بنجاح',
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(EmployeeError(_getErrorMessage(error)));
    } finally {
      _isUpdating = false;
    }
  }

  // UPDATE ORDER STATUS

  Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    if (_isUpdating || isClosed) return;

    if (!_statusTransitions.containsValue(status)) {
      emit(const EmployeeError('حالة الطلب المطلوبة غير صحيحة'));
      return;
    }

    _isUpdating = true;
    emit(const EmployeeUpdating());

    try {
      final updatedStatus = await updateOrderStatusUseCase(
        orderId: orderId,
        status: status,
      );

      if (isClosed) return;

      emit(
        EmployeeStatusUpdated(
          status: updatedStatus,
          message: 'تم تحديث حالة الطلب بنجاح',
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(EmployeeError(_getErrorMessage(error)));
    } finally {
      _isUpdating = false;
    }
  }

  // ERROR HANDLING

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }

      if (error.response == null) {
        return 'تعذر الاتصال بالسيرفر، تأكدي من الإنترنت';
      }

      switch (error.response?.statusCode) {
        case 400:
          return 'البيانات المرسلة غير صحيحة';
        case 401:
          return 'انتهت صلاحية تسجيل الدخول';
        case 403:
          return 'ليس لديك صلاحية لتنفيذ هذا الإجراء';
        case 404:
          return 'الطلب غير موجود';
        case 409:
          return 'لا يمكن تنفيذ هذا التغيير على الطلب';
        default:
          return 'حدث خطأ أثناء الاتصال بالسيرفر';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  // RESET

  void reset() {
    if (isClosed) return;

    _isUpdating = false;
    emit(const EmployeeInitial());
  }
}
