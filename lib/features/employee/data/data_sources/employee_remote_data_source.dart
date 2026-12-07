import 'package:dio/dio.dart';
import 'package:el_nada_market/features/employee/data/models/update_order_items_result_model.dart';

import '../models/employee_order_model.dart';

class EmployeeRemoteDataSource {
  final Dio dio;

  EmployeeRemoteDataSource(this.dio);

  // GET ALL ORDERS

  Future<List<EmployeeOrderModel>> getOrders() async {
    final response = await dio.get('/employee/orders');

    final data = _parseResponse(response.data);

    if (data['success'] != true || data['orders'] is! List) {
      throw Exception(data['message'] ?? 'فشل تحميل الطلبات');
    }

    return (data['orders'] as List).map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid order format');
      }

      return EmployeeOrderModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // GET ORDER DETAILS

  Future<EmployeeOrderModel> getOrderDetails(int orderId) async {
    final response = await dio.get('/employee/orders/$orderId');

    final data = _parseResponse(response.data);

    if (data['success'] != true || data['order'] is! Map) {
      throw Exception(data['message'] ?? 'فشل تحميل تفاصيل الطلب');
    }

    return EmployeeOrderModel.fromJson(
      Map<String, dynamic>.from(data['order']),
    );
  }

  // UPDATE ORDER ITEMS

  Future<UpdateOrderItemsResultModel> updateOrderItems({
    required int orderId,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await dio.put(
      '/employee/orders/$orderId/items',
      data: {'items': items},
    );

    final data = _parseResponse(response.data);

    if (data['success'] != true || data['order'] is! Map) {
      throw Exception(data['message'] ?? 'فشل تعديل الطلب');
    }

    return UpdateOrderItemsResultModel.fromJson(
      Map<String, dynamic>.from(data['order']),
    );
  }

  // UPDATE ORDER STATUS

  Future<String> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final response = await dio.patch(
      '/employee/orders/$orderId/status',
      data: {'status': status},
    );

    final data = _parseResponse(response.data);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'فشل تحديث حالة الطلب');
    }

    return data['status']?.toString() ?? status;
  }

  // RESPONSE PARSER

  Map<String, dynamic> _parseResponse(dynamic response) {
    if (response is! Map) {
      throw const FormatException('Invalid server response');
    }

    return Map<String, dynamic>.from(response);
  }
}
