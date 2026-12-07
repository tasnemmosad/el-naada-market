import 'package:el_nada_market/features/orders/presentation/manager/orders_state.dart';
import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_state.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';
import 'package:el_nada_market/features/orders/presentation/manager/orders_cubit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/core/theme/app_colors.dart';

class EditOrderScreen extends StatefulWidget {
  final int orderId;
  final List<dynamic> initialItems;

  const EditOrderScreen({
    super.key,
    required this.orderId,
    required this.initialItems,
  });

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  // Product ID -> Quantity
  final Map<int, double> quantities = {};

  final TextEditingController searchController = TextEditingController();

  bool saving = false;

  @override
  void initState() {
    super.initState();

    _initializeQuantities();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final cubit = context.read<ProductsCubit>();

      if (cubit.state is ProductsInitial || cubit.state is ProductsError) {
        cubit.getProducts();
      }
    });
  }

  // INITIALIZE QUANTITIES

  void _initializeQuantities() {
    for (final item in widget.initialItems) {
      if (item is! Map) continue;

      final productId = int.tryParse(item['product_id']?.toString() ?? '');

      final quantity = double.tryParse(item['quantity']?.toString() ?? '');

      if (productId != null &&
          productId > 0 &&
          quantity != null &&
          quantity > 0 &&
          quantity.isFinite) {
        quantities[productId] = quantity;
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // CHANGE QUANTITY

  void changeQuantity(int productId, double change) {
    if (saving) return;

    setState(() {
      final current = quantities[productId] ?? 0;

      final updated = double.parse((current + change).toStringAsFixed(2));

      if (updated <= 0) {
        quantities.remove(productId);
      } else {
        quantities[productId] = updated;
      }
    });
  }

  // REMOVE PRODUCT

  void removeProduct(int productId) {
    if (saving) return;

    setState(() {
      quantities.remove(productId);
    });
  }

  // FORMAT NUMBERS

  String formatNumber(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  // CALCULATE TOTAL

  double calculateTotal(List<Product> products) {
    double total = 0;

    for (final product in products) {
      final quantity = quantities[product.id] ?? 0;

      total += quantity * product.unitPrice;
    }

    return total;
  }

  // SAVE ORDER

  Future<void> saveOrder() async {
    if (saving) return;

    if (quantities.isEmpty) {
      _showMessage('يجب اختيار منتج واحد على الأقل', isError: true);
      return;
    }

    setState(() {
      saving = true;
    });

    final items = quantities.entries.map((entry) {
      return <String, dynamic>{
        'product_id': entry.key,
        'quantity': entry.value,
      };
    }).toList();

    try {
      final ordersCubit = context.read<OrdersCubit>();

      final success = await ordersCubit.updateOrderItems(
        orderId: widget.orderId,
        items: items,
      );

      if (!mounted) return;

      if (success) {
        _showMessage('تم تعديل الطلب بنجاح');

        Navigator.pop(context, true);
      } else {
        final currentState = ordersCubit.state;

        final message = currentState is OrdersError
            ? currentState.message
            : 'فشل تعديل الطلب، حاولي مرة أخرى';

        setState(() {
          saving = false;
        });

        _showMessage(message, isError: true);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        saving = false;
      });

      _showMessage('حدث خطأ: $error', isError: true);
    }
  }

  // SHOW MESSAGE

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          title: const Text('تعديل الطلب'),
          centerTitle: true,
          backgroundColor: AppColors.background,
        ),

        body: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, productsState) {
            List<Product> products = [];

            if (productsState is ProductsLoaded) {
              products = productsState.products;
            } else if (productsState is ProductsActionSuccess) {
              products = productsState.products;
            }

            // LOADING

            if (productsState is ProductsLoading ||
                productsState is ProductsInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              );
            }

            // ERROR

            if (productsState is ProductsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(productsState.message, textAlign: TextAlign.center),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: () {
                          context.read<ProductsCubit>().getProducts();
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final search = searchController.text.trim();

            // FILTER PRODUCTS

            final filteredProducts = products.where((product) {
              final selected = quantities.containsKey(product.id);

              final matchesSearch =
                  search.isEmpty ||
                  product.nameAr.contains(search) ||
                  product.nameEn.toLowerCase().contains(search.toLowerCase());

              return (product.inStock || selected) && matchesSearch;
            }).toList();

            return Column(
              children: [
                // SEARCH
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: searchController,
                    enabled: !saving,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحثي عن منتج...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // PRODUCTS
                Expanded(
                  child: filteredProducts.isEmpty
                      ? const Center(child: Text('لا توجد منتجات متاحة'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];

                            final quantity = quantities[product.id] ?? 0;

                            return _productCard(
                              product: product,
                              quantity: quantity,
                            );
                          },
                        ),
                ),

                // BOTTOM TOTAL
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الإجمالي المتوقع',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          Text(
                            '${formatNumber(calculateTotal(products))} جنيه',
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: saving ? null : saveOrder,

                          icon: saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save),

                          label: Text(
                            saving ? 'جاري الحفظ...' : 'حفظ تعديلات الطلب',
                          ),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // PRODUCT CARD

  Widget _productCard({required Product product, required double quantity}) {
    final unavailable = !product.inStock;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.nameAr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${formatNumber(product.unitPrice)} جنيه / ${product.unitOfMsrSo}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                if (unavailable) ...[
                  const SizedBox(height: 5),

                  const Text(
                    'غير متاح حالياً',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],

                if (quantity > 0) ...[
                  const SizedBox(height: 5),

                  Text(
                    'الإجمالي: ${formatNumber(quantity * product.unitPrice)} جنيه',
                    style: const TextStyle(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          if (quantity == 0)
            IconButton.filled(
              onPressed: saving || unavailable
                  ? null
                  : () => changeQuantity(product.id, 1),

              icon: const Icon(Icons.add),

              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: saving
                      ? null
                      : () => changeQuantity(product.id, -0.25),
                  icon: const Icon(Icons.remove_circle_outline),
                  color: Colors.red,
                ),

                Text(
                  formatNumber(quantity),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                IconButton(
                  onPressed: saving || unavailable
                      ? null
                      : () => changeQuantity(product.id, 0.25),
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppColors.primaryGreen,
                ),
              ],
            ),

          if (quantity > 0)
            IconButton(
              tooltip: 'حذف المنتج',
              onPressed: saving ? null : () => removeProduct(product.id),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
        ],
      ),
    );
  }
}
