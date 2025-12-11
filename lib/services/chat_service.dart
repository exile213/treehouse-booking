import '../models/message_model.dart';
import 'realtime_db_service.dart';

class ChatService {
  final RealtimeDatabaseService _realtimeDb = RealtimeDatabaseService();

  // Send message
  Future<void> sendMessage(String userId, String userName, String text) async {
    final message = MessageModel(
      userId: userId,
      userName: userName,
      text: text,
      timestamp: DateTime.now(),
    );
    await _realtimeDb.sendMessage(message);
  }

  // Get all messages
  Future<List<MessageModel>> getMessages() async {
    return await _realtimeDb.getMessages();
  }

  // Stream messages (real-time)
  Stream<List<MessageModel>> streamMessages() {
    return _realtimeDb.streamMessages();
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    await _realtimeDb.deleteMessage(messageId);
  }
}




