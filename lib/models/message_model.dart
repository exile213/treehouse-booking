class MessageModel {
  final String? id;
  final String userId;
  final String userName;
  final String text;
  final DateTime timestamp;

  MessageModel({
    this.id,
    required this.userId,
    required this.userName,
    required this.text,
    required this.timestamp,
  });

  // Convert to Map for Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'text': text,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  // Create from Realtime Database Map
  factory MessageModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return MessageModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      text: map['text'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // Copy with method for updates
  MessageModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? text,
    DateTime? timestamp,
  }) {
    return MessageModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}




