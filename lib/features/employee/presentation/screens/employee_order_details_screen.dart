import 'package:el_nada_market/features/products/presentation/manager/products_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/core/theme/app_colors.dart';

import 'package:el_nada_market/features/employee/domain/entitites/employee_order.dart';
import 'package:el_nada_market/features/employee/domain/entitites/employee_order_item.dart';

import 'package:el_nada_market/features/employee/presentation/manager/employee_cubit.dart';
import 'package:el_nada_market/features/employee/presentation/manager/employee_state.dart';

import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';

class EmployeeOrderDetailsScreen extends StatefulWidget {
  final int orderId;

  const EmployeeOrderDetailsScreen({super.key, required this.orderId});

  @override
  State<EmployeeOrderDetailsScreen> createState() =>
      _EmployeeOrderDetailsScreenState();
}

class _EmployeeOrderDetailsScreenState
    extends State<EmployeeOrderDetailsScreen> {
  EmployeeOrder? order;

  final Map<int, double> quantities = {};
  final Map<int, double> originalQuantities = {};

  bool saving = false;
  bool hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();

    context.read<EmployeeCubit>().loadOrderDetails(widget.orderId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final cubit = context.read<ProductsCubit>();

      if (cubit.state is ProductsInitial || cubit.state is ProductsError) {
        cubit.getProducts();
      }
    });
  }

  // INITIALIZE ORDER

  void _initializeOrder(EmployeeOrder data) {
    order = data;

    quantities.clear();
    originalQuantities.clear();

    for (final item in data.items) {
      quantities[item.productId] = item.quantity;
      originalQuantities[item.productId] = item.quantity;
    }

    hasUnsavedChanges = false;
    saving = false;
  }

  // STATUS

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
        return status;
    }
  }

  String? _nextStatus(String status) {
    switch (status) {
      case 'new':
        return 'processing';
      case 'processing':
        return 'out_for_delivery';
      case 'out_for_delivery':
        return 'delivered';
      default:
        return null;
    }
  }

  // FIND ORDER ITEM

  EmployeeOrderItem? _findOrderItem(int productId) {
    for (final item in order?.items ?? []) {
      if (item.productId == productId) {
        return item;
      }
    }

    return null;
  }

  // FIND PRODUCT

  Product? _findProduct(int productId) {
    final state = context.read<ProductsCubit>().state;

    if (state is ProductsLoaded) {
      for (final product in state.products) {
        if (product.id == productId) return product;
      }
    }

    if (state is ProductsActionSuccess) {
      for (final product in state.products) {
        if (product.id == productId) return product;
      }
    }

    return null;
  }

  String _productName(int productId) {
    final item = _findOrderItem(productId);

    if (item != null) return item.productName;

    final product = _findProduct(productId);

    return product?.nameAr ?? 'منتج جديد';
  }

  double _unitPrice(int productId) {
    final item = _findOrderItem(productId);

    if (item != null) return item.unitPrice;

    final product = _findProduct(productId);

    return product?.unitPrice ?? 0;
  }

  // TOTAL

  double get _calculatedTotal {
    double total = 0;

    for (final entry in quantities.entries) {
      total += _unitPrice(entry.key) * entry.value;
    }

    return total;
  }

  // CHECK CHANGES

  bool _hasChanges() {
    if (quantities.length != originalQuantities.length) {
      return true;
    }

    for (final entry in quantities.entries) {
      if (originalQuantities[entry.key] != entry.value) {
        return true;
      }
    }

    return false;
  }

  void _updateChanges() {
    hasUnsavedChanges = _hasChanges();
  }

  // UPDATE QUANTITY

  void _changeQuantity(int productId, double quantity) {
    if (quantity <= 0) return;

    setState(() {
      quantities[productId] = double.parse(quantity.toStringAsFixed(2));

      _updateChanges();
    });
  }

  // SAVE ITEMS

  Future<void> _saveItems() async {
    if (saving || !hasUnsavedChanges) return;

    if (quantities.isEmpty) {
      _showMessage('يجب أن يحتوي الطلب على منتج واحد على الأقل');
      return;
    }

    final items = quantities.entries.map((entry) {
      return <String, dynamic>{
        'product_id': entry.key,
        'quantity': entry.value,
      };
    }).toList();

    setState(() {
      saving = true;
    });

    await context.read<EmployeeCubit>().updateOrderItems(
      orderId: widget.orderId,
      items: items,
    );
  }

  // CHANGE STATUS

  Future<void> _changeStatus(String status) async {
    if (saving) return;

    if (hasUnsavedChanges) {
      _showMessage('احفظ تعديلات المنتجات أولاً');
      return;
    }

    setState(() {
      saving = true;
    });

    await context.read<EmployeeCubit>().updateOrderStatus(
      orderId: widget.orderId,
      status: status,
    );
  }

  // MESSAGE

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // ADD PRODUCT

  Future<void> _showProducts() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'إضافة منتج للطلب',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<ProductsCubit, ProductsState>(
                      builder: (context, state) {
                        if (state is ProductsLoading ||
                            state is ProductsInitial) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        List<Product> products = [];

                        if (state is ProductsLoaded) {
                          products = state.products;
                        } else if (state is ProductsActionSuccess) {
                          products = state.products;
                        }

                        if (state is ProductsError) {
                          return Center(child: Text(state.message));
                        }

                        if (products.isEmpty) {
                          return const Center(
                            child: Text('لا توجد منتجات متاحة'),
                          );
                        }

                        return ListView.builder(
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];

                            final alreadyAdded = quantities.containsKey(
                              product.id,
                            );

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primaryGreen
                                    .withValues(alpha: 0.1),
                                child: const Icon(
                                  Icons.shopping_basket_outlined,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              title: Text(product.nameAr),
                              subtitle: Text(
                                '${product.unitPrice.toStringAsFixed(2)} جنيه / ${product.unitOfMsrSo}',
                              ),
                              trailing: Icon(
                                alreadyAdded
                                    ? Icons.check_circle
                                    : Icons.add_circle_outline,
                                color: AppColors.primaryGreen,
                              ),
                              onTap: () {
                                if (!product.inStock) {
                                  ScaffoldMessenger.of(
                                    sheetContext,
                                  ).showSnackBar(
                                    const SnackBar(
                                      content: Text('المنتج غير متاح حاليًا'),
                                    ),
                                  );
                                  return;
                                }

                                if (alreadyAdded) {
                                  ScaffoldMessenger.of(
                                    sheetContext,
                                  ).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'المنتج موجود بالفعل في الطلب',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                setState(() {
                                  quantities[product.id] = 1.0;
                                  _updateChanges();
                                });

                                Navigator.pop(sheetContext);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<EmployeeCubit, EmployeeState>(
        listener: (context, state) {
          if (state is EmployeeOrderDetailsLoaded) {
            setState(() {
              _initializeOrder(state.order);
            });
          }

          if (state is EmployeeUpdating) {
            setState(() {
              saving = true;
            });
          }

          if (state is EmployeeUpdated) {
            setState(() {
              saving = false;
            });

            _showMessage(state.message);

            context.read<EmployeeCubit>().loadOrderDetails(widget.orderId);
          }

          if (state is EmployeeStatusUpdated) {
            setState(() {
              saving = false;
            });

            _showMessage(state.message);

            context.read<EmployeeCubit>().loadOrderDetails(widget.orderId);
          }

          if (state is EmployeeError) {
            setState(() {
              saving = false;
            });

            _showMessage(state.message);
          }
        },
        builder: (context, state) {
          if (state is EmployeeOrderDetailsLoading && order == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (order == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('تفاصيل الطلب')),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('تعذر تحميل تفاصيل الطلب'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        context.read<EmployeeCubit>().loadOrderDetails(
                          widget.orderId,
                        );
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }

          final currentOrder = order!;
          final status = currentOrder.status;
          final nextStatus = _nextStatus(status);
          final delivered = status == 'delivered';

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('طلب رقم #${currentOrder.id}'),
              backgroundColor: AppColors.background,
              centerTitle: true,
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildOrderTimeline(status),

                const SizedBox(height: 20),

                const Text(
                  'منتجات الطلب',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                if (quantities.isEmpty)
                  const Center(child: Text('لا توجد منتجات في الطلب'))
                else
                  ...quantities.entries.map((entry) {
                    return _productCard(
                      productId: entry.key,
                      quantity: entry.value,
                      disabled: delivered || saving,
                    );
                  }),

                if (!delivered) ...[
                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: saving ? null : _showProducts,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة منتج'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: saving || !hasUnsavedChanges ? null : _saveItems,
                    icon: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      saving
                          ? 'جاري الحفظ...'
                          : hasUnsavedChanges
                          ? 'حفظ تعديلات الطلب'
                          : 'لا توجد تعديلات للحفظ',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade400,
                      padding: const EdgeInsets.all(15),
                    ),
                  ),

                  if (hasUnsavedChanges) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'يجب حفظ تعديلات المنتجات قبل تحديث حالة الطلب',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ],
                ],

                const SizedBox(height: 20),

                _infoCard(
                  'إجمالي الطلب',
                  '${_calculatedTotal.toStringAsFixed(2)} جنيه',
                  Icons.payments_outlined,
                ),

                if (nextStatus != null) ...[
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: saving || hasUnsavedChanges
                          ? null
                          : () => _changeStatus(nextStatus),
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(
                        'تحديث الحالة إلى ${_statusName(nextStatus)}',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ] else if (delivered) ...[
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'تم تسليم الطلب بنجاح',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // PRODUCT CARD

  Widget _productCard({
    required int productId,
    required double quantity,
    required bool disabled,
  }) {
    final productName = _productName(productId);
    final unitPrice = _unitPrice(productId);

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    productName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: disabled
                      ? null
                      : () {
                          setState(() {
                            quantities.remove(productId);
                            _updateChanges();
                          });
                        },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),

            Row(
              children: [
                IconButton(
                  onPressed: disabled
                      ? null
                      : () {
                          if (quantity > 0.25) {
                            _changeQuantity(productId, quantity - 0.25);
                          }
                        },
                  icon: const Icon(Icons.remove_circle_outline),
                ),

                Expanded(
                  child: TextFormField(
                    key: ValueKey('$productId-$quantity'),
                    initialValue: quantity.toStringAsFixed(2),
                    enabled: !disabled,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'الكمية',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      final parsed = double.tryParse(value);

                      if (parsed != null && parsed.isFinite && parsed > 0) {
                        quantities[productId] = parsed;
                        _updateChanges();
                      }
                    },
                  ),
                ),

                IconButton(
                  onPressed: disabled
                      ? null
                      : () {
                          _changeQuantity(productId, quantity + 0.25);
                        },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'سعر الوحدة: ${unitPrice.toStringAsFixed(2)} جنيه',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // INFO CARD

  Widget _infoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ORDER TIMELINE

  Widget _buildOrderTimeline(String status) {
    const steps = [
      ('new', 'جديد'),
      ('processing', 'جاري التجهيز'),
      ('out_for_delivery', 'جاري التوصيل'),
      ('delivered', 'تم التوصيل'),
    ];

    final currentIndex = steps.indexWhere((step) => step.$1 == status);

    return Card(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تتبع حالة الطلب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            ...List.generate(steps.length, (index) {
              final completed = currentIndex >= 0 && currentIndex >= index;

              final isCurrent = currentIndex == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: completed ? AppColors.primaryGreen : Colors.grey,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        steps[index].$2,
                        style: TextStyle(
                          fontWeight: isCurrent
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: completed
                              ? AppColors.primaryGreen
                              : Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (isCurrent)
                      const Text(
                        'الحالة الحالية',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
