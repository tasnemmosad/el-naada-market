import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:el_nada_market/core/di/set_up_locator.dart';
import 'package:el_nada_market/core/theme/app_colors.dart';
import 'package:el_nada_market/features/orders/presentation/manager/orders_cubit.dart';
import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_state.dart';
import 'package:el_nada_market/features/cart/manager/cart_cubit.dart';
import 'package:el_nada_market/features/cart/manager/cart_state.dart';
import 'package:el_nada_market/features/cart/presentation/cart_screen.dart';
import '../widgets/product_card.dart';

class ProductCategoryScreen extends StatefulWidget {
  final String title;
  final String category;
  final VoidCallback? onHome;

  const ProductCategoryScreen({
    super.key,
    required this.title,
    required this.category,
    this.onHome,
  });

  @override
  State<ProductCategoryScreen> createState() => _ProductCategoryScreenState();
}

class _ProductCategoryScreenState extends State<ProductCategoryScreen> {
  @override
  void initState() {
    super.initState();

  
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ProductsCubit>().refreshProducts();
    });
  }

  
  // BUILD


  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // HOME BUTTON
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed:
                        widget.onHome ?? () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('الرئيسية'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // CATEGORY TITLE
                Text(
                  widget.title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 14),

                // PRODUCTS LIST
                Expanded(
                  child: BlocBuilder<ProductsCubit, ProductsState>(
                    builder: (context, productsState) {
                      // LOADING

                      if (productsState is ProductsLoading ||
                          productsState is ProductsInitial) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryGreen,
                          ),
                        );
                      }

                      // ERROR

                      if (productsState is ProductsError) {
                        return _buildError(context, productsState.message);
                      }

                      // GET PRODUCTS

                      final List<Product> allProducts =
                          productsState is ProductsLoaded
                          ? productsState.products
                          : productsState is ProductsActionSuccess
                          ? productsState.products
                          : [];

                      // FILTER BY CATEGORY

                      final products = allProducts
                          .where(
                            (product) =>
                                product.category.trim().toLowerCase() ==
                                widget.category.trim().toLowerCase(),
                          )
                          .toList();

                      // EMPTY PRODUCTS

                      if (products.isEmpty) {
                        return RefreshIndicator(
                          color: AppColors.primaryGreen,
                          onRefresh: () {
                            return context
                                .read<ProductsCubit>()
                                .refreshProducts();
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 180),
                              Center(
                                child: Text(
                                  'لا توجد منتجات في هذا القسم',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // PRODUCTS

                      return RefreshIndicator(
                        color: AppColors.primaryGreen,
                        onRefresh: () {
                          return context
                              .read<ProductsCubit>()
                              .refreshProducts();
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: products.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final product = products[index];

                            return _ProductItem(
                              key: ValueKey(product.id),
                              product: product,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // CART BUTTON
                BlocBuilder<CartCubit, CartState>(
                  builder: (context, state) {
                    final int itemCount = state is CartUpdated
                        ? state.quantities.values
                              .where((quantity) => quantity > 0)
                              .length
                        : 0;

                    return SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: itemCount == 0
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                      create: (_) => sl<OrdersCubit>(),
                                      child: const CartScreen(),
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.border,
                          disabledForegroundColor: AppColors.textSecondary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'عرض سلتي ($itemCount)',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // ERROR WIDGET


  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 45, color: Colors.red),

            const SizedBox(height: 12),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textPrimary),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: () {
                context.read<ProductsCubit>().refreshProducts();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}


// PRODUCT ITEM


class _ProductItem extends StatelessWidget {
  final Product product;

  const _ProductItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartCubit, CartState, double>(
      selector: (state) {
        if (state is CartUpdated) {
          return state.quantities[product.id] ?? 0.0;
        }

        return 0.0;
      },
      builder: (context, quantity) {
        return ProductCard(
          key: ValueKey(product.id),
          product: product,
          quantity: quantity,

          onIncrease: () {
            context.read<CartCubit>().increase(product);
          },

          onDecrease: () {
            context.read<CartCubit>().decrease(product.id);
          },
        );
      },
    );
  }
}
