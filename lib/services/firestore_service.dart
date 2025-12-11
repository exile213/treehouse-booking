import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/treehouse_model.dart';
import '../models/booking_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== TREEHOUSE OPERATIONS ==========

  // Create treehouse
  Future<String> createTreehouse(TreehouseModel treehouse) async {
    try {
      final docRef = await _firestore
          .collection('treehouses')
          .add(treehouse.toFirestoreMap());
      return docRef.id;
    } catch (e) {
      throw 'Error creating treehouse: ${e.toString()}';
    }
  }

  // Get treehouse by ID
  Future<TreehouseModel?> getTreehouse(String id) async {
    try {
      final doc = await _firestore.collection('treehouses').doc(id).get();
      if (doc.exists) {
        return TreehouseModel.fromFirestoreMap(id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'Error getting treehouse: ${e.toString()}';
    }
  }

  // Get all treehouses
  Future<List<TreehouseModel>> getAllTreehouses() async {
    try {
      final snapshot = await _firestore.collection('treehouses').get();
      return snapshot.docs
          .map((doc) => TreehouseModel.fromFirestoreMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw 'Error getting treehouses: ${e.toString()}';
    }
  }

  // Stream all treehouses (real-time)
  Stream<List<TreehouseModel>> streamTreehouses() {
    return _firestore.collection('treehouses').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TreehouseModel.fromFirestoreMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Update treehouse
  Future<void> updateTreehouse(String id, TreehouseModel treehouse) async {
    try {
      await _firestore.collection('treehouses').doc(id).update(
          treehouse.copyWith(updatedAt: DateTime.now()).toFirestoreMap());
    } catch (e) {
      throw 'Error updating treehouse: ${e.toString()}';
    }
  }

  // Delete treehouse
  Future<void> deleteTreehouse(String id) async {
    try {
      await _firestore.collection('treehouses').doc(id).delete();
    } catch (e) {
      throw 'Error deleting treehouse: ${e.toString()}';
    }
  }

  // ========== BOOKING OPERATIONS ==========

  // Create booking
  Future<String> createBooking(BookingModel booking) async {
    try {
      final docRef =
          await _firestore.collection('bookings').add(booking.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Error creating booking: ${e.toString()}';
    }
  }

  // Get booking by ID
  Future<BookingModel?> getBooking(String id) async {
    try {
      final doc = await _firestore.collection('bookings').doc(id).get();
      if (doc.exists) {
        return BookingModel.fromMap(id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'Error getting booking: ${e.toString()}';
    }
  }

  // Get bookings by user ID
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw 'Error getting user bookings: ${e.toString()}';
    }
  }

  // Stream user bookings (real-time)
  Stream<List<BookingModel>> streamUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get all bookings (Admin only)
  Future<List<BookingModel>> getAllBookings() async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw 'Error getting all bookings: ${e.toString()}';
    }
  }

  // Stream all bookings (real-time, Admin only)
  Stream<List<BookingModel>> streamAllBookings() {
    return _firestore
        .collection('bookings')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Update booking status
  Future<void> updateBookingStatus(String id, String status) async {
    try {
      await _firestore.collection('bookings').doc(id).update({'status': status});
    } catch (e) {
      throw 'Error updating booking status: ${e.toString()}';
    }
  }

  // Delete booking
  Future<void> deleteBooking(String id) async {
    try {
      await _firestore.collection('bookings').doc(id).delete();
    } catch (e) {
      throw 'Error deleting booking: ${e.toString()}';
    }
  }
}




