import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  // Create or update user
  Future<void> createOrUpdateUser(UserModel user) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(user.id)
          .set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw 'Error creating/updating user: ${e.toString()}';
    }
  }

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(userId, doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'Error getting user: ${e.toString()}';
    }
  }

  // Get user role
  Future<String> getUserRole(String userId) async {
    try {
      final user = await getUser(userId);
      return user?.role ?? 'User';
    } catch (e) {
      return 'User'; // Default to User on error
    }
  }

  // Update user role
  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(userId)
          .update({'role': role});
    } catch (e) {
      throw 'Error updating user role: ${e.toString()}';
    }
  }

  // Stream user data
  Stream<UserModel?> streamUser(String userId) {
    return _firestore
        .collection(_collection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(userId, doc.data()!);
      }
      return null;
    });
  }

  // Check if user is admin
  Future<bool> isAdmin(String userId) async {
    final role = await getUserRole(userId);
    return role == 'Admin';
  }
}




