class BookingModel {
  final String? id;
  final String userId;
  final String treehouseId;
  final String treehouseName;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double totalPrice;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final DateTime? createdAt;

  BookingModel({
    this.id,
    required this.userId,
    required this.treehouseId,
    required this.treehouseName,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.totalPrice,
    this.status = 'pending',
    this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'treehouseId': treehouseId,
      'treehouseName': treehouseName,
      'checkIn': checkIn.toIso8601String(),
      'checkOut': checkOut.toIso8601String(),
      'guests': guests,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // Create from Firestore Map
  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      treehouseId: map['treehouseId'] ?? '',
      treehouseName: map['treehouseName'] ?? '',
      checkIn: DateTime.parse(map['checkIn']),
      checkOut: DateTime.parse(map['checkOut']),
      guests: map['guests'] ?? 1,
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : null,
    );
  }

  // Copy with method for updates
  BookingModel copyWith({
    String? id,
    String? userId,
    String? treehouseId,
    String? treehouseName,
    DateTime? checkIn,
    DateTime? checkOut,
    int? guests,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      treehouseId: treehouseId ?? this.treehouseId,
      treehouseName: treehouseName ?? this.treehouseName,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      guests: guests ?? this.guests,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Calculate number of nights
  int get nights {
    return checkOut.difference(checkIn).inDays;
  }
}




