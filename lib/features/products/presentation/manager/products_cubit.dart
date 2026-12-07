import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:el_nada_market/features/products/domian/usecases/add_product.dart';
import 'package:el_nada_market/features/products/domian/usecases/add_product_price.dart';
import 'package:el_nada_market/features/products/domian/usecases/get_all_products.dart';
import 'package:el_nada_market/features/products/domian/usecases/get_products.dart';
import 'package:el_nada_market/features/products/domian/usecases/update_product.dart';
import 'package:el_nada_market/features/products/domian/usecases/upload_product_image.dart';

import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final GetProductsUseCase getProductsUseCase;
  final GetAllProductsUseCase getAllProductsUseCase;
  final AddProductUseCase addProductUseCase;
  final AddProductPriceUseCase addProductPriceUseCase;
  final UploadProductImageUseCase uploadProductImageUseCase;
  final UpdateProductUseCase updateProductUseCase;

  ProductsCubit({
    required this.getProductsUseCase,
    required this.getAllProductsUseCase,
    required this.addProductUseCase,
    required this.addProductPriceUseCase,
    required this.uploadProductImageUseCase,
    required this.updateProductUseCase,
  }) : super(const ProductsInitial());

  List<Product> _products = [];

  // GET PRODUCTS FOR CUSTOMER

  Future<void> getProducts() async {
    if (isClosed) return;

    emit(const ProductsLoading());

    try {
      final products = await getProductsUseCase();

      if (isClosed) return;

      _products = List<Product>.unmodifiable(products);

      emit(ProductsLoaded(_products));
    } catch (error) {
      if (isClosed) return;

      emit(ProductsError(_errorMessage(error)));
    }
  }

  // REFRESH CUSTOMER PRODUCTS

  Future<void> refreshProducts() async {
    await getProducts();
  }

  // GET PRODUCTS FOR ADMIN

  Future<void> getAllProductsForAdmin() async {
    if (isClosed) return;

    emit(const ProductsLoading());

    try {
      final products = await getAllProductsUseCase();

      if (isClosed) return;

      _products = List<Product>.unmodifiable(products);

      emit(ProductsLoaded(_products));
    } catch (error) {
      if (isClosed) return;

      emit(ProductsError(_errorMessage(error)));
    }
  }

  // ADD PRODUCT

  Future<void> addProduct({
    required String nameEn,
    required String nameAr,
    required String category,
    required String unitOfMsrPo,
    required String unitOfMsrSo,
    String? photoUrl,
    required bool inStock,
    required double unitPrice,
  }) async {
    if (isClosed) return;

    emit(const ProductsActionLoading());

    try {
      await addProductUseCase(
        nameEn: nameEn,
        nameAr: nameAr,
        category: category,
        unitOfMsrPo: unitOfMsrPo,
        unitOfMsrSo: unitOfMsrSo,
        photoUrl: photoUrl,
        inStock: inStock,
        unitPrice: unitPrice,
      );

      await _refreshAdminProducts('تم إضافة المنتج بنجاح');
    } catch (error) {
      if (isClosed) return;

      emit(ProductsError(_errorMessage(error)));
    }
  }

  // ADD PRODUCT PRICE

  Future<void> addProductPrice({
    required int productId,
    required double unitPrice,
  }) async {
    if (isClosed) return;

    if (unitPrice <= 0 || !unitPrice.isFinite) {
      emit(ProductsError('السعر يجب أن يكون أكبر من صفر'));
      return;
    }

    emit(const ProductsActionLoading());

    try {
      await addProductPriceUseCase(productId: productId, unitPrice: unitPrice);

      await _refreshAdminProducts('تم تحديث السعر بنجاح');
    } catch (error) {
      if (isClosed) return;

      emit(ProductsError(_errorMessage(error)));
    }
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
    if (isClosed) return;

    emit(const ProductsActionLoading());

    try {
      await updateProductUseCase(
        productId: productId,
        nameEn: nameEn,
        nameAr: nameAr,
        category: category,
        unitOfMsrPo: unitOfMsrPo,
        unitOfMsrSo: unitOfMsrSo,
        photoUrl: photoUrl,
        inStock: inStock,
      );

      await _refreshAdminProducts('تم تعديل المنتج بنجاح');
    } catch (error) {
      if (isClosed) return;

      emit(ProductsError(_errorMessage(error)));
    }
  }

  // UPLOAD IMAGE

  Future<String> uploadProductImage(String filePath) async {
    try {
      return await uploadProductImageUseCase(filePath);
    } catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  // REFRESH ADMIN PRODUCTS AFTER ACTION

  Future<void> _refreshAdminProducts(String message) async {
    if (isClosed) return;

    final products = await getAllProductsUseCase();

    if (isClosed) return;

    _products = List<Product>.unmodifiable(products);

    emit(ProductsActionSuccess(message: message, products: _products));
  }

  // ERROR MESSAGE

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
