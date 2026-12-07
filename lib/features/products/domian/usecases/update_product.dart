

import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

class UpdateProductUseCase {
  final ProductsRepository repository;

  const UpdateProductUseCase(this.repository);

  Future<void> call({
    required int productId,
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
  }) {
    return repository.updateProduct(
      productId: productId,
      nameEn: nameEn,
      nameAr: nameAr,
      category: category,
      unitOfMsrPo: unitOfMsrPo,
      unitOfMsrSo: unitOfMsrSo,
      photoUrl: photoUrl,
      inStock: inStock,
    );
  }
}
