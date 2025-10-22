class InventoryItem {
  final String productName;
  final double quantity;
  final String unit;
  final DateTime? expiryDate;

  InventoryItem({
    required this.productName,
    required this.quantity,
    required this.unit,
    this.expiryDate,
  });
}
