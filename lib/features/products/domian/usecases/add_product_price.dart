


import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

class AddProductPriceUseCase {
  final ProductsRepository repository;

  const AddProductPriceUseCase(this.repository);

  Future<void> call({
    required int productId,
    required double unitPrice,
  }) {
    return repository.addProductPrice(
      productId: productId,
      unitPrice: unitPrice,
    );
  }
}
