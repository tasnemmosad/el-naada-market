import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/core/theme/app_colors.dart';
import 'package:el_nada_market/features/auth/domain/entities/auth_user.dart';
import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/presentation/manager/employee_cubit.dart';
import 'package:el_nada_market/features/employee/presentation/manager/employee_state.dart';
import 'package:el_nada_market/features/employee/presentation/screens/employee_order_details_screen.dart';

class EmployeeOrdersScreen extends StatefulWidget {
  final AuthUser user;
  final VoidCallback onLogout;

  const EmployeeOrdersScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<EmployeeOrdersScreen> createState() => _EmployeeOrdersScreenState();
}

class _EmployeeOrdersScreenState extends State<EmployeeOrdersScreen> {
  String selectedStatus = 'all';

  final Map<String, String> statuses = {
    'all': 'الكل',
    'new': 'جديد',
    'processing': 'جاري التجهيز',
    'out_for_delivery': 'جاري التوصيل',
    'delivered': 'تم التسليم',
  };

  @override
  void initState() {
    super.initState();
    context.read<EmployeeCubit>().loadOrders();
  }

  Color statusColor(String status) {
    switch (status) {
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

  String statusName(String status) {
    return statuses[status] ?? status;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: const Text(
            'إدارة الطلبات',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout),
              tooltip: 'تسجيل الخروج',
            ),
          ],
        ),
        body: BlocBuilder<EmployeeCubit, EmployeeState>(
          builder: (context, state) {
            if (state is EmployeeOrdersLoading || state is EmployeeInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is EmployeeError) {
              return _errorView(state.message);
            }

            if (state is! EmployeeOrdersLoaded) {
              return const Center(child: CircularProgressIndicator());
            }

            final List<EmployeeOrder> orders = state.orders;

            final filteredOrders = selectedStatus == 'all'
                ? orders
                : orders
                      .where((order) => order.status == selectedStatus)
                      .toList();

            return RefreshIndicator(
              onRefresh: () => context.read<EmployeeCubit>().refreshOrders(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _welcomeCard(),

                  const SizedBox(height: 20),

                  const Text(
                    'حالات الطلبات',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _statusSummary(orders),

                  const SizedBox(height: 20),

                  const Text(
                    'الطلبات',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _statusFilters(),

                  const SizedBox(height: 12),

                  if (filteredOrders.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(child: Text('لا توجد طلبات في هذه الحالة')),
                    )
                  else
                    ...filteredOrders.map(_orderCard),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _welcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً بك في لوحة الموظف',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.user.nickname,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'يمكنك متابعة الطلبات وتعديل المنتجات والكميات وتحديث حالة الطلب',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _statusSummary(List<EmployeeOrder> orders) {
    final Map<String, int> counts = {
      'new': 0,
      'processing': 0,
      'out_for_delivery': 0,
      'delivered': 0,
    };

    for (final order in orders) {
      if (counts.containsKey(order.status)) {
        counts[order.status] = counts[order.status]! + 1;
      }
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _summaryCard('طلبات جديدة', counts['new']!, Colors.blue),
        _summaryCard('جاري التجهيز', counts['processing']!, Colors.orange),
        _summaryCard(
          'جاري التوصيل',
          counts['out_for_delivery']!,
          Colors.deepPurple,
        ),
        _summaryCard('تم التسليم', counts['delivered']!, Colors.green),
      ],
    );
  }

  Widget _summaryCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Flexible(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: statuses.entries.map((entry) {
          final selected = selectedStatus == entry.key;

          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              selectedColor: AppColors.primaryGreen.withValues(alpha: 0.15),
              onSelected: (_) {
                setState(() {
                  selectedStatus = entry.key;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _orderCard(EmployeeOrder order) {
    final status = order.status;

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          'طلب رقم #${order.id}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الإجمالي: ${order.total.toStringAsFixed(2)} جنيه'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusName(status),
                  style: TextStyle(
                    color: statusColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<EmployeeCubit>(),
                child: EmployeeOrderDetailsScreen(orderId: order.id),
              ),
            ),
          ).then((_) {
            if (mounted) {
              context.read<EmployeeCubit>().loadOrders();
            }
          });
        },
      ),
    );
  }

  Widget _errorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<EmployeeCubit>().loadOrders();
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
