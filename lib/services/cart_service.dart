import '../models/cart_item_model.dart';
import '../models/treehouse_model.dart';
import 'realtime_db_service.dart';

class CartService {
  final RealtimeDatabaseService _realtimeDb = RealtimeDatabaseService();

  // Add treehouse to cart
  Future<void> addTreehouseToCart(String userId, TreehouseModel treehouse) async {
    final cartItem = CartItemModel(
      treehouseId: treehouse.id!,
      treehouseName: treehouse.name,
      price: treehouse.price,
      quantity: 1,
      addedAt: DateTime.now(),
    );
    await _realtimeDb.addToCart(userId, cartItem);
  }

  // Get cart items
  Future<List<CartItemModel>> getCartItems(String userId) async {
    return await _realtimeDb.getCartItems(userId);
  }

  // Stream cart items (real-time)
  Stream<List<CartItemModel>> streamCartItems(String userId) {
    return _realtimeDb.streamCartItems(userId);
  }

  // Update item quantity
  Future<void> updateQuantity(String userId, String itemId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(userId, itemId);
    } else {
      await _realtimeDb.updateCartItemQuantity(userId, itemId, quantity);
    }
  }

  // Remove item from cart
  Future<void> removeItem(String userId, String itemId) async {
    await _realtimeDb.removeFromCart(userId, itemId);
  }

  // Clear cart
  Future<void> clearCart(String userId) async {
    await _realtimeDb.clearCart(userId);
  }

  // Calculate total price
  double calculateTotal(List<CartItemModel> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
}




