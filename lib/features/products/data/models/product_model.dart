import 'package:el_nada_market/features/products/domian/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.category,
    super.unitOfMsrPo = '',
    required super.unitOfMsrSo,
    super.imageUrl,
    required super.inStock,
    required super.unitPrice,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final stockValue = json['in_stock'];

    return ProductModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      nameAr: json['name_ar']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      unitOfMsrPo: json['unit_of_msr_po']?.toString() ?? '',
      unitOfMsrSo: json['unit_of_msr_so']?.toString() ?? '',
      imageUrl: json['photo_url']?.toString(),
      inStock:
          stockValue == true ||
          stockValue == 1 ||
          stockValue.toString().toLowerCase() == 'true' ||
          stockValue.toString() == '1',
      unitPrice: double.tryParse((json['unit_price'] ?? 0).toString()) ?? 0.0,
    );
  }
}
