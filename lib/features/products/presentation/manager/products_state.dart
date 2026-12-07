import 'package:el_nada_market/features/products/domian/entities/product.dart';

abstract class ProductsState {
  const ProductsState();
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsActionLoading extends ProductsState {
  const ProductsActionLoading();
}

class ProductsLoaded extends ProductsState {
  final List<Product> products;

  const ProductsLoaded(this.products);
}

class ProductsActionSuccess extends ProductsState {
  final String message;
  final List<Product> products;

  const ProductsActionSuccess({required this.message, required this.products});
}

class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);
}
