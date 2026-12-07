
import '../entities/product.dart';

abstract class ProductsRepository {
  Future<List<Product>> getProducts();

  Future<List<Product>> getAllProductsForAdmin();

  Future<int> addProduct({
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
    required double unitPrice,
  });

  Future<void> updateProduct({
    required int productId,
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
  });

  Future<void> addProductPrice({
    required int productId,
    required double unitPrice,
  });

  Future<String> uploadProductImage(String filePath);
}
