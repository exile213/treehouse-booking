import 'package:firebase_database/firebase_database.dart';
import '../models/treehouse_model.dart';
import '../models/message_model.dart';
import '../models/cart_item_model.dart';

class RealtimeDatabaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // ========== TREEHOUSE OPERATIONS ==========

  // Create treehouse
  Future<String> createTreehouse(TreehouseModel treehouse) async {
    try {
      final ref = _database.child('treehouses').push();
      await ref.set(treehouse.toRealtimeMap());
      return ref.key!;
    } catch (e) {
      throw 'Error creating treehouse: ${e.toString()}';
    }
  }

  // Get treehouse by ID
  Future<TreehouseModel?> getTreehouse(String id) async {
    try {
      final snapshot = await _database.child('treehouses').child(id).get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return TreehouseModel.fromRealtimeMap(id, data);
      }
      return null;
    } catch (e) {
      throw 'Error getting treehouse: ${e.toString()}';
    }
  }

  // Get all treehouses
  Future<List<TreehouseModel>> getAllTreehouses() async {
    try {
      final snapshot = await _database.child('treehouses').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return data.entries.map((entry) {
          return TreehouseModel.fromRealtimeMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList();
      }
      return [];
    } catch (e) {
      throw 'Error getting treehouses: ${e.toString()}';
    }
  }

  // Stream all treehouses (real-time)
  Stream<List<TreehouseModel>> streamTreehouses() {
    return _database.child('treehouses').onValue.map((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        return data.entries.map((entry) {
          return TreehouseModel.fromRealtimeMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList();
      }
      return <TreehouseModel>[];
    });
  }

  // Update treehouse
  Future<void> updateTreehouse(String id, TreehouseModel treehouse) async {
    try {
      await _database
          .child('treehouses')
          .child(id)
          .update(treehouse.copyWith(updatedAt: DateTime.now()).toRealtimeMap());
    } catch (e) {
      throw 'Error updating treehouse: ${e.toString()}';
    }
  }

  // Delete treehouse
  Future<void> deleteTreehouse(String id) async {
    try {
      await _database.child('treehouses').child(id).remove();
    } catch (e) {
      throw 'Error deleting treehouse: ${e.toString()}';
    }
  }

  // ========== CART OPERATIONS ==========

  // Add item to cart
  Future<void> addToCart(String userId, CartItemModel item) async {
    try {
      final ref = _database.child('carts').child(userId).child('items').push();
      await ref.set(item.toMap());
    } catch (e) {
      throw 'Error adding to cart: ${e.toString()}';
    }
  }

  // Get cart items
  Future<List<CartItemModel>> getCartItems(String userId) async {
    try {
      final snapshot =
          await _database.child('carts').child(userId).child('items').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return data.entries.map((entry) {
          return CartItemModel.fromMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList();
      }
      return [];
    } catch (e) {
      throw 'Error getting cart items: ${e.toString()}';
    }
  }

  // Stream cart items (real-time)
  Stream<List<CartItemModel>> streamCartItems(String userId) {
    return _database
        .child('carts')
        .child(userId)
        .child('items')
        .onValue
        .map((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        return data.entries.map((entry) {
          return CartItemModel.fromMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList();
      }
      return <CartItemModel>[];
    });
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(
      String userId, String itemId, int quantity) async {
    try {
      await _database
          .child('carts')
          .child(userId)
          .child('items')
          .child(itemId)
          .update({'quantity': quantity});
    } catch (e) {
      throw 'Error updating cart item: ${e.toString()}';
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String userId, String itemId) async {
    try {
      await _database
          .child('carts')
          .child(userId)
          .child('items')
          .child(itemId)
          .remove();
    } catch (e) {
      throw 'Error removing from cart: ${e.toString()}';
    }
  }

  // Clear cart
  Future<void> clearCart(String userId) async {
    try {
      await _database.child('carts').child(userId).child('items').remove();
    } catch (e) {
      throw 'Error clearing cart: ${e.toString()}';
    }
  }

  // ========== MESSAGE OPERATIONS ==========

  // Send message
  Future<String> sendMessage(MessageModel message) async {
    try {
      final ref = _database.child('messages').push();
      await ref.set(message.toMap());
      return ref.key!;
    } catch (e) {
      throw 'Error sending message: ${e.toString()}';
    }
  }

  // Get all messages
  Future<List<MessageModel>> getMessages() async {
    try {
      final snapshot = await _database.child('messages').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return data.entries.map((entry) {
          return MessageModel.fromMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      }
      return [];
    } catch (e) {
      throw 'Error getting messages: ${e.toString()}';
    }
  }

  // Stream messages (real-time)
  Stream<List<MessageModel>> streamMessages() {
    return _database.child('messages').onValue.map((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        final messages = data.entries.map((entry) {
          return MessageModel.fromMap(
            entry.key.toString(),
            entry.value as Map<dynamic, dynamic>,
          );
        }).toList();
        messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        return messages;
      }
      return <MessageModel>[];
    });
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _database.child('messages').child(messageId).remove();
    } catch (e) {
      throw 'Error deleting message: ${e.toString()}';
    }
  }
}




