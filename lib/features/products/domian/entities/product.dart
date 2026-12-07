
class Product {
  final int id;
  final String nameAr;
  final String nameEn;
  final String category;
  final String unitOfMsrPo;
  final String unitOfMsrSo;
  final String? imageUrl;
  final bool inStock;
  final double unitPrice;

  const Product({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.unitOfMsrPo,
    required this.unitOfMsrSo,
    required this.imageUrl,
    required this.inStock,
    required this.unitPrice,
  });
}
