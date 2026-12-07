
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/features/orders/presentation/manager/orders_cubit.dart';
import 'package:el_nada_market/features/orders/presentation/manager/orders_state.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  void _loadOrder() {
    context.read<OrdersCubit>().loadOrderDetails(widget.orderId);
  }

  String _statusName(String status) {
    switch (status) {
      case 'new':
        return 'جديد';
      case 'processing':
        return 'جاري التجهيز';
      case 'out_for_delivery':
        return 'جاري التوصيل';
      case 'delivered':
        return 'تم التوصيل';
      default:
        return 'حالة غير معروفة';
    }
  }

  String _paymentName(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'الدفع نقداً';
      case 'wallet':
        return 'المحفظة الإلكترونية';
      default:
        return method;
    }
  }

  String _deliveryName(String type) {
    switch (type.toLowerCase()) {
      case 'delivery':
        return 'توصيل للمنزل';
      case 'pickup':
        return 'استلام من الفرع';
      default:
        return type;
    }
  }

  double _number(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF7F8F5),
        appBar: AppBar(
          title: Text('تتبع الطلب #${widget.orderId}'),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocConsumer<OrdersCubit, OrdersState>(
          listener: (context, state) {
            if (state is OrdersError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is OrderDetailsLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is OrderDetailsLoaded) {
              final order = state.order;

              return RefreshIndicator(
                onRefresh: () async {
                  await context
                      .read<OrdersCubit>()
                      .loadOrderDetails(widget.orderId);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildStatusCard(
                      order['status']?.toString() ?? 'new',
                    ),

                    const SizedBox(height: 16),

                    _buildOrderInfo(order),

                    const SizedBox(height: 16),

                    _buildProducts(order),

                    const SizedBox(height: 16),

                    _buildTotal(order),
                  ],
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
                      const Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadOrder,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Center(
              child: ElevatedButton(
                onPressed: _loadOrder,
                child: const Text('تحميل تفاصيل الطلب'),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // STATUS TIMELINE
  // ==========================================

  Widget _buildStatusCard(String status) {
    const steps = [
      ('new', 'جديد', Icons.receipt_long),
      ('processing', 'جاري التجهيز', Icons.inventory_2_outlined),
      ('out_for_delivery', 'جاري التوصيل', Icons.delivery_dining),
      ('delivered', 'تم التوصيل', Icons.check_circle_outline),
    ];

    final currentIndex = steps.indexWhere(
      (step) => step.$1 == status,
    );

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'حالة طلبك',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),

          ...List.generate(steps.length, (index) {
            final completed =
                currentIndex >= 0 && index <= currentIndex;

            final current = index == currentIndex;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Icon(
                        completed
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: completed
                            ? const Color(0xff24834B)
                            : Colors.grey,
                        size: 28,
                      ),
                      if (index != steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: index < currentIndex
                                ? const Color(0xff24834B)
                                : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            steps[index].$2,
                            style: TextStyle(
                              fontWeight: current
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 15,
                              color: completed
                                  ? const Color(0xff24834B)
                                  : Colors.grey,
                            ),
                          ),
                          if (current)
                            const Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: Text(
                                'حالة طلبك الحالية',
                                style: TextStyle(
                                  color: Color(0xff24834B),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(),
          const Text(
            'اسحب الشاشة لأسفل لتحديث حالة الطلب',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ORDER INFORMATION
  // ==========================================

  Widget _buildOrderInfo(Map<String, dynamic> order) {
    final deliveryType =
        order['delivery_type']?.toString() ?? '';

    final paymentMethod =
        order['payment_method']?.toString() ?? '';

    final address =
        order['delivery_address']?.toString() ?? '';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'معلومات الطلب',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _infoRow(
            Icons.confirmation_number_outlined,
            'رقم الطلب',
            '#${order['id'] ?? widget.orderId}',
          ),

          _infoRow(
            Icons.local_shipping_outlined,
            'طريقة الاستلام',
            _deliveryName(deliveryType),
          ),

          _infoRow(
            Icons.payment_outlined,
            'طريقة الدفع',
            _paymentName(paymentMethod),
          ),

          if (address.isNotEmpty)
            _infoRow(
              Icons.location_on_outlined,
              'العنوان',
              address,
            ),
        ],
      ),
    );
  }

  // ==========================================
  // ORDER PRODUCTS
  // ==========================================

  Widget _buildProducts(Map<String, dynamic> order) {
    final items = order['items'] as List? ?? [];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المنتجات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          if (items.isEmpty)
            const Text('لا توجد منتجات في الطلب')
          else
            ...items.map((item) {
              if (item is! Map) {
                return const SizedBox.shrink();
              }

              final name =
                  item['product_name']?.toString() ?? 'منتج';

              final quantity = _number(item['quantity']);
              final unitPrice = _number(item['unit_price']);
              final subtotal = _number(item['subtotal']);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_basket_outlined,
                          color: Color(0xff24834B),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${subtotal.toStringAsFixed(2)} جنيه',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${quantity.toStringAsFixed(2)} × ${unitPrice.toStringAsFixed(2)} جنيه',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const Divider(height: 18),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==========================================
  // TOTAL
  // ==========================================

  Widget _buildTotal(Map<String, dynamic> order) {
    final total = _number(order['total']);

    return _card(
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'الإجمالي النهائي',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '${total.toStringAsFixed(2)} جنيه',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xff24834B),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xff24834B),
          ),
          const SizedBox(width: 10),
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
