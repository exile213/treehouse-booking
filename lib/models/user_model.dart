class UserModel {
  final String id;
  final String email;
  final String role; // 'Admin' or 'User'
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  // Create from Map (from Firestore)
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      role: map['role'] ?? 'User',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : null,
    );
  }

  // Create from Firebase Auth User
  factory UserModel.fromFirebaseUser(String userId, String email, String role) {
    return UserModel(
      id: userId,
      email: email,
      role: role,
      createdAt: DateTime.now(),
    );
  }

  // Copy with method for updates
  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}




