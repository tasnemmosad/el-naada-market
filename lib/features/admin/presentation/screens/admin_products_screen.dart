import 'package:el_nada_market/features/admin/presentation/screens/edit_product_screen.dart';
import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/presentation/screens/add_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/core/di/set_up_locator.dart';
import 'package:el_nada_market/core/theme/app_colors.dart';

import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_state.dart';
import 'package:el_nada_market/features/products/presentation/widgets/edit_product_price_dialog.dart';

class AdminProductsScreen extends StatelessWidget {
  final bool managePrices;

  const AdminProductsScreen({super.key, this.managePrices = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductsCubit>()..getAllProductsForAdmin(),
      child: _AdminProductsView(managePrices: managePrices),
    );
  }
}

class _AdminProductsView extends StatelessWidget {
  final bool managePrices;

  const _AdminProductsView({required this.managePrices});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,

        // APP BAR
        appBar: AppBar(
          title: Text(
            managePrices ? 'إدارة الأسعار' : 'إدارة المنتجات',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: AppColors.background,
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: () {
                context.read<ProductsCubit>().getAllProductsForAdmin();
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),

        // ADD PRODUCT BUTTON
        floatingActionButton: managePrices
            ? null
            : FloatingActionButton.extended(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                onPressed: () async {
                  final cubit = context.read<ProductsCubit>();

                  await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const AddProductScreen(),
                      ),
                    ),
                  );

                  // No extra API request here.
                  // Cubit already refreshes products after success.
                },
                icon: const Icon(Icons.add),
                label: const Text('إضافة منتج'),
              ),

        // PRODUCTS BODY
        body: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            // LOADING
            if (state is ProductsLoading ||
                state is ProductsInitial ||
                state is ProductsActionLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              );
            }

            // ERROR
            if (state is ProductsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message, textAlign: TextAlign.center),

                      const SizedBox(height: 12),

                      ElevatedButton.icon(
                        onPressed: () {
                          context
                              .read<ProductsCubit>()
                              .getAllProductsForAdmin();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // GET PRODUCTS FROM STATE
            final List<Product> products = state is ProductsLoaded
                ? state.products
                : state is ProductsActionSuccess
                ? state.products
                : [];

            // EMPTY PRODUCTS
            if (products.isEmpty) {
              return RefreshIndicator(
                color: AppColors.primaryGreen,
                onRefresh: () {
                  return context.read<ProductsCubit>().getAllProductsForAdmin();
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200),
                    Center(child: Text('لا توجد منتجات')),
                  ],
                ),
              );
            }

            // PRODUCTS LIST
            return RefreshIndicator(
              color: AppColors.primaryGreen,
              onRefresh: () {
                return context.read<ProductsCubit>().getAllProductsForAdmin();
              },
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final product = products[index];

                  return _productCard(context, product);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // PRODUCT CARD
  Widget _productCard(BuildContext context, Product product) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // PRODUCT IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),

              const SizedBox(width: 12),

              // PRODUCT INFORMATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nameAr,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      product.nameEn,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${product.unitPrice.toStringAsFixed(2)} جنيه / ${product.unitOfMsrSo}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      product.inStock ? 'متاح للبيع' : 'غير متاح',
                      style: TextStyle(
                        color: product.inStock
                            ? AppColors.primaryGreen
                            : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                '#${product.id}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),

          const Divider(height: 24),

          // PRICE MANAGEMENT
          if (managePrices)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  EditProductPriceDialog.show(context, product);
                },
                icon: const Icon(Icons.price_change_outlined),
                label: const Text('تعديل السعر'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                ),
              ),
            )
          // EDIT PRODUCT
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final cubit = context.read<ProductsCubit>();

                  await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: EditProductScreen(product: product),
                      ),
                    ),
                  );

                  // No extra refresh.
                  // UpdateProductUseCase flow refreshes the list.
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تعديل بيانات المنتج'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // IMAGE PLACEHOLDER
  Widget _imagePlaceholder() {
    return Container(
      width: 70,
      height: 70,
      color: AppColors.border,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textSecondary,
      ),
    );
  }
}
