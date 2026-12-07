import 'package:dio/dio.dart';

import '../models/product_model.dart';

class ProductsRemoteDataSource {
  final Dio dio;

  ProductsRemoteDataSource(this.dio);

  // GET PRODUCTS
  Future<List<ProductModel>> getProducts() async {
    final response = await dio.get('/products');

    final data = Map<String, dynamic>.from(response.data as Map);

    final productsJson = data['products'] as List? ?? [];

    return productsJson
        .map(
          (item) =>
              ProductModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  // GET ALL PRODUCTS FOR ADMIN
  Future<List<ProductModel>> getAllProductsForAdmin() async {
    final response = await dio.get('/products/admin/all');

    final data = Map<String, dynamic>.from(response.data as Map);

    final productsJson = data['products'] as List? ?? [];

    return productsJson
        .map(
          (item) =>
              ProductModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  // ADD PRODUCT
  Future<int> addProduct({
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
    required double unitPrice,
  }) async {
    final response = await dio.post(
      '/products',
      data: {
        'name_en': nameEn,
        'name_ar': nameAr,
        'category': category,
        'unit_of_msr_po': unitOfMsrPo,
        'unit_of_msr_so': unitOfMsrSo,
        'photo_url': photoUrl,
        'in_stock': inStock,
        'unit_price': unitPrice,
      },
    );

    final data = Map<String, dynamic>.from(response.data as Map);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'فشل إضافة المنتج');
    }

    return int.parse(data['productId'].toString());
  }

  // UPDATE PRODUCT
  Future<void> updateProduct({
    required int productId,
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
  }) async {
    final response = await dio.put(
      '/products/$productId',
      data: {
        'name_en': nameEn,
        'name_ar': nameAr,
        'category': category,
        'unit_of_msr_po': unitOfMsrPo,
        'unit_of_msr_so': unitOfMsrSo,
        'photo_url': photoUrl,
        'in_stock': inStock,
      },
    );

    final data = Map<String, dynamic>.from(response.data as Map);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'فشل تعديل المنتج');
    }
  }

  // ADD PRODUCT PRICE
  Future<void> addProductPrice({
    required int productId,
    required double unitPrice,
  }) async {
    final response = await dio.post(
      '/products/$productId/prices',
      data: {'unit_price': unitPrice},
    );

    final data = Map<String, dynamic>.from(response.data as Map);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'فشل إضافة السعر');
    }
  }

  // UPLOAD PRODUCT IMAGE
  Future<String> uploadProductImage(String filePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        filePath,
        filename: filePath.split('/').last,
      ),
    });

    final response = await dio.post('/products/upload-image', data: formData);

    final data = Map<String, dynamic>.from(response.data as Map);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'فشل رفع الصورة');
    }

    final photoUrl = data['photo_url']?.toString();

    if (photoUrl == null || photoUrl.isEmpty) {
      throw Exception('السيرفر لم يرجع رابط الصورة');
    }

    return photoUrl;
  }
}
