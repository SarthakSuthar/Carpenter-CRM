// 1. The Item (Product Catalog)
class Item {
  final int? id;
  final String name;
  final String measurement; // e.g., 'kg', 'ltr', 'box'
  final double rate;

  Item({
    this.id,
    required this.name,
    required this.measurement,
    required this.rate,
  });

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String,
      measurement: map['measurement'] as String,
      rate: map['rate'] as double,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'measurement': measurement, 'rate': rate};
  }
}

// 2. The Cart Item
class CartItem {
  int itemId;
  String? itemName; // Clean Name (e.g., "Kitchen")
  String unitDetails; // Specs (e.g., "(30x40) x 2")
  double quantity;
  double rate;

  CartItem({
    required this.itemId,
    this.itemName,
    this.unitDetails = "",
    required this.quantity,
    required this.rate,
  });

  double get totalAmount => (quantity * rate).toDouble();

  // Helper for UI/PDF
  String get fullName =>
      unitDetails.isEmpty ? (itemName ?? "") : "$itemName $unitDetails";

  Map<String, dynamic> toMap(int orderId) {
    return {
      'order_id': orderId,
      'item_id': itemId,
      'quantity': quantity,
      'amount': totalAmount,
      'description': unitDetails,
    };
  }
}

// 3. The Full Order
class FullOrder {
  final int? id;
  final String customerName;
  final int? createdAt;
  final List<String> notes;
  final List<CartItem> items;

  FullOrder({
    this.id,
    required this.customerName,
    this.createdAt,
    required this.notes,
    required this.items,
  });

  double get grandTotal =>
      items.fold(0.0, (sum, item) => sum + item.totalAmount);
}
