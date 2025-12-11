class TreehouseModel {
  final String? id;
  final String name;
  final String description;
  final double price;
  final int capacity;
  final List<String> amenities;
  final List<String> images;
  final bool available;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TreehouseModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.capacity,
    required this.amenities,
    required this.images,
    this.available = true,
    this.createdAt,
    this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'capacity': capacity,
      'amenities': amenities,
      'images': images,
      'available': available,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // Convert to Map for Realtime Database
  Map<String, dynamic> toRealtimeMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'capacity': capacity,
      'amenities': amenities,
      'images': images,
      'available': available,
      'createdAt': createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  // Create from Firestore Map
  factory TreehouseModel.fromFirestoreMap(String id, Map<String, dynamic> map) {
    return TreehouseModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      capacity: map['capacity'] ?? 0,
      amenities: List<String>.from(map['amenities'] ?? []),
      images: List<String>.from(map['images'] ?? []),
      available: map['available'] ?? true,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
    );
  }

  // Create from Realtime Database Map
  factory TreehouseModel.fromRealtimeMap(String id, Map<dynamic, dynamic> map) {
    return TreehouseModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      capacity: map['capacity'] ?? 0,
      amenities: List<String>.from(map['amenities'] ?? []),
      images: List<String>.from(map['images'] ?? []),
      available: map['available'] ?? true,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int)
          : null,
    );
  }

  // Copy with method for updates
  TreehouseModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? capacity,
    List<String>? amenities,
    List<String>? images,
    bool? available,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TreehouseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      capacity: capacity ?? this.capacity,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      available: available ?? this.available,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}




