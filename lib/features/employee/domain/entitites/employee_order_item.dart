
class EmployeeOrderItem {
  final int id;
  final int productId;
  final int priceId;
  final String productName;
  final double unitPrice;
  final double quantity;
  final double subtotal;

  const EmployeeOrderItem({
    required this.id,
    required this.productId,
    required this.priceId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });
}
