
import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

import '../entities/product.dart';


class GetAllProductsUseCase {
  final ProductsRepository repository;

  const GetAllProductsUseCase(this.repository);

  Future<List<Product>> call() {
    return repository.getAllProductsForAdmin();
  }
}
