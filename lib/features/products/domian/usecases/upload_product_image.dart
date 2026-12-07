


import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

class UploadProductImageUseCase {
  final ProductsRepository repository;

  const UploadProductImageUseCase(this.repository);

  Future<String> call(String filePath) {
    return repository.uploadProductImage(filePath);
  }
}
