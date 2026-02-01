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

  // Convert DB Map to Object
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String,
      measurement: map['measurement'] as String,
      rate: map['rate'] as double,
    );
  }

  // Convert Object to Map (for seeding/inserting items)
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'measurement': measurement, 'rate': rate};
  }
}

// 2. The Cart Item (Helper for the Order)
// This doesn't map 1:1 to a table, but represents the 'order_line_items' logic
class CartItem {
  final int itemId;
  final String? itemName; // Optional: purely for UI display after fetching
  final int quantity;
  final double rate; // The rate at the moment of sale

  CartItem({
    required this.itemId,
    this.itemName,
    required this.quantity,
    required this.rate,
  });

  double get totalAmount => rate * quantity;

  // Convert to Map for insertion into 'order_line_items'
  Map<String, dynamic> toMap(int orderId) {
    return {
      'order_id': orderId,
      'item_id': itemId,
      'quantity': quantity,
      'amount': totalAmount, // Snapshot of value
    };
  }
}

// 3. The Full Order (Composite Object)
class FullOrder {
  final int? id;
  final String customerName;
  final int? createdAt; // Stored as millis
  final List<String> notes;
  final List<CartItem> items;

  FullOrder({
    this.id,
    required this.customerName,
    this.createdAt,
    required this.notes,
    required this.items,
  });

  // Helper to calculate grand total of the order
  double get grandTotal => items.fold(0, (sum, item) => sum + item.totalAmount);
}
