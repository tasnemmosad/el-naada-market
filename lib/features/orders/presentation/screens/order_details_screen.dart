

import 'package:el_nada_market/core/di/set_up_locator.dart';
import 'package:el_nada_market/core/theme/app_colors.dart';
import 'package:el_nada_market/features/orders/presentation/manager/orders_cubit.dart';
import 'package:el_nada_market/features/orders/presentation/manager/orders_state.dart';
import 'package:el_nada_market/features/orders/presentation/screens/edit_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderDetailsScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrdersCubit>()..loadOrderDetails(orderId),
      child: _OrderDetailsView(orderId: orderId),
    );
  }
}

class _OrderDetailsView extends StatelessWidget {
  final int orderId;

  const _OrderDetailsView({
    required this.orderId,
  });

  String _money(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '') ?? 0;

    return number
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _delivery(String? value) {
    switch (value) {
      case 'delivery':
        return 'توصيل للمنزل';
      case 'pickup':
        return 'استلام من المحل';
      default:
        return 'غير معروف';
    }
  }

  String _payment(String? value) {
    switch (value) {
      case 'cash':
        return 'كاش';
      case 'card':
        return 'كارت';
      case 'wallet':
        return 'محفظة إلكترونية';
      default:
        return value ?? 'غير معروف';
    }
  }

  String _status(String? value) {
    switch (value) {
      case 'new':
        return 'جديد';
      case 'processing':
        return 'جاري التجهيز';
      case 'out_for_delivery':
        return 'جاري التوصيل';
      case 'delivered':
        return 'تم التوصيل';
      default:
        return value ?? 'غير معروف';
    }
  }

  Color _statusColor(String? value) {
    switch (value) {
      case 'new':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      case 'out_for_delivery':
        return Colors.deepPurple;
      case 'delivered':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // فتح شاشة تعديل الطلب
  Future<void> _editOrder(
    BuildContext context,
    List<dynamic> items,
  ) async {
    final ordersCubit = context.read<OrdersCubit>();

    final initialItems = items
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: ordersCubit,
          child: EditOrderScreen(
            orderId: orderId,
            initialItems: initialItems,
          ),
        ),
      ),
    );

    if (result == true && context.mounted) {
      await ordersCubit.loadOrderDetails(orderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('تفاصيل الطلب #$orderId'),
          centerTitle: true,
          backgroundColor: AppColors.background,
        ),
        body: BlocConsumer<OrdersCubit, OrdersState>(
          listener: (context, state) {
            if (state is OrdersError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is OrderDetailsLoading ||
                state is OrdersInitial ||
                state is OrdersLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryGreen,
                ),
              );
            }

            if (state is OrdersError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context
                              .read<OrdersCubit>()
                              .loadOrderDetails(orderId);
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is! OrderDetailsLoaded) {
              return const SizedBox.shrink();
            }

            final order = state.order;

            final status = order['status']?.toString() ?? 'new';

            // التعديل مسموح فقط والطلب جديد
            final canEdit = status == 'new';

            final items =
                order['items'] as List<dynamic>? ?? const [];

            return RefreshIndicator(
              color: AppColors.primaryGreen,
              onRefresh: () async {
                await context
                    .read<OrdersCubit>()
                    .loadOrderDetails(orderId);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  // حالة الطلب
                  _section(
                    title: 'حالة الطلب',
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 12,
                            color: _statusColor(status),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _status(status),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: _statusColor(status),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // بيانات الطلب
                  _section(
                    title: 'بيانات الطلب',
                    children: [
                      _infoRow(
                        'رقم الطلب',
                        '#${order['id']}',
                      ),
                      _infoRow(
                        'الحالة',
                        _status(status),
                      ),
                      _infoRow(
                        'طريقة الاستلام',
                        _delivery(
                          order['delivery_type']?.toString(),
                        ),
                      ),
                      _infoRow(
                        'طريقة الدفع',
                        _payment(
                          order['payment_method']?.toString(),
                        ),
                      ),
                      if (order['delivery_type'] == 'delivery')
                        _infoRow(
                          'عنوان التوصيل',
                          order['delivery_address']?.toString() ??
                              'غير متاح',
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // زر تعديل الطلب
                  if (canEdit) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'يمكنك إضافة أو حذف المنتجات وتعديل الكميات قبل بدء تجهيز الطلب.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _editOrder(context, items);
                              },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('تعديل الطلب'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.lock_outline,
                            color: Colors.orange,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'بدأ تجهيز طلبك، لم يعد تعديل المنتجات أو الكميات متاحاً.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // المنتجات
                  _section(
                    title: 'المنتجات',
                    children: [
                      if (items.isEmpty)
                        const Text('لا توجد منتجات في الطلب')
                      else
                        for (final item in items)
                          if (item is Map)
                            _productRow(
                              name: item['product_name']?.toString() ?? '',
                              quantity: _money(item['quantity']),
                              unitPrice: _money(item['unit_price']),
                              subtotal: _money(item['subtotal']),
                            ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // الإجمالي
                  _section(
                    title: 'الإجمالي النهائي',
                    children: [
                      _infoRow(
                        'الإجمالي',
                        '${_money(order['total'])} جنيه',
                        bold: true,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const Divider(height: 26),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productRow({
    required String name,
    required String quantity,
    required String unitPrice,
    required String subtotal,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الكمية: $quantity',
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            'سعر الوحدة: $unitPrice جنيه',
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'الإجمالي: $subtotal جنيه',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 20),
        ],
      ),
    );
  }
}
