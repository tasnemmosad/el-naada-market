

import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/domian/repos/products_repository.dart';

import '../data_sources/products_remote_data_source.dart';

class ProductsRepositoryImpl
    implements ProductsRepository {
  final ProductsRemoteDataSource remoteDataSource;

  ProductsRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<List<Product>> getProducts() {
    return remoteDataSource.getProducts();
  }

  @override
  Future<List<Product>> getAllProductsForAdmin() {
    return remoteDataSource.getAllProductsForAdmin();
  }

  @override
  Future<int> addProduct({
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
    required double unitPrice,
  }) {
    return remoteDataSource.addProduct(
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

  @override
  Future<void> updateProduct({
    required int productId,
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
  }) {
    return remoteDataSource.updateProduct(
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

  @override
  Future<void> addProductPrice({
    required int productId,
    required double unitPrice,
  }) {
    return remoteDataSource.addProductPrice(
      productId: productId,
      unitPrice: unitPrice,
    );
  }

  @override
  Future<String> uploadProductImage(
    String filePath,
  ) {
    return remoteDataSource.uploadProductImage(filePath);
  }
}
