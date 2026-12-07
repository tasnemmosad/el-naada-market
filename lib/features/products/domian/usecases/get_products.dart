
import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

import '../entities/product.dart';


class GetProductsUseCase {
  final ProductsRepository repository;

  const GetProductsUseCase(this.repository);

  Future<List<Product>> call() {
    return repository.getProducts();
  }
}
