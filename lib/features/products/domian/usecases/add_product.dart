


import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

class AddProductUseCase {
  final ProductsRepository repository;

  const AddProductUseCase(this.repository);

  Future<int> call({
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
    required double unitPrice,
  }) {
    return repository.addProduct(
      nameEn: nameEn,
      nameAr: nameAr,
      category: category,
      unitOfMsrPo: unitOfMsrPo,
      unitOfMsrSo: unitOfMsrSo,
      photoUrl: photoUrl,
      inStock: inStock,
      unitPrice: unitPrice,
    );
  }
}
