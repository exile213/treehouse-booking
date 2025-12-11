class CartItemModel {
  final String? id;
  final String treehouseId;
  final String treehouseName;
  final double price;
  final int quantity;
  final DateTime addedAt;

  CartItemModel({
    this.id,
    required this.treehouseId,
    required this.treehouseName,
    required this.price,
    this.quantity = 1,
    required this.addedAt,
  });

  // Convert to Map for Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'treehouseId': treehouseId,
      'treehouseName': treehouseName,
      'price': price,
      'quantity': quantity,
      'addedAt': addedAt.millisecondsSinceEpoch,
    };
  }

  // Create from Realtime Database Map
  factory CartItemModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return CartItemModel(
      id: id,
      treehouseId: map['treehouseId'] ?? '',
      treehouseName: map['treehouseName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      addedAt: DateTime.fromMillisecondsSinceEpoch(
        map['addedAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // Calculate total price for this item
  double get totalPrice => price * quantity;

  // Copy with method for updates
  CartItemModel copyWith({
    String? id,
    String? treehouseId,
    String? treehouseName,
    double? price,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      treehouseId: treehouseId ?? this.treehouseId,
      treehouseName: treehouseName ?? this.treehouseName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}




