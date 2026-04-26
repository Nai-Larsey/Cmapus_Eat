import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetches the user's data from Firestore.
  Future<Map<String, dynamic>> getUserData(String uid) async {
    try {
      final DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) throw Exception('Profile not found.');
      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to fetch user data: $e');
    }
  }

  /// Creates a new user profile with cafeteria and role.
  Future<void> createUserProfile(String uid, Map<String, dynamic> userData) async {
    try {
      await _firestore.collection('users').doc(uid).set(userData);
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  // --- Order Management Methods ---

  /// Returns a real-time stream of orders for a specific student and cafeteria.
  Stream<List<Map<String, dynamic>>> getUserOrdersStream(String uid, String cafeteria) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .where('cafeteria', isEqualTo: cafeteria)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  /// Returns a real-time stream of all orders for a specific cafeteria (Admin Kitchen View).
  Stream<List<Map<String, dynamic>>> getAllOrdersStream(String cafeteria) {
    return _firestore
        .collection('orders')
        .where('cafeteria', isEqualTo: cafeteria)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  /// Updates the status of an order (Admin Only).
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': newStatus,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// PLACES AN ORDER using a FIRESTORE TRANSACTION.
  Future<void> placeOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double totalPrice,
    required String cafeteria,
  }) async {
    return _firestore.runTransaction((transaction) async {
      // 1. READ PHASE: Fetch all snapshots first
      final List<DocumentSnapshot> snapshots = [];
      for (var item in items) {
        final menuRef = _firestore.collection('menu').doc(item['id']);
        snapshots.add(await transaction.get(menuRef));
      }

      // 2. CHECK AND WRITE PHASE: Perform all logic and updates
      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final menuSnap = snapshots[i];
        
        if (!menuSnap.exists) throw Exception('Item "${item['name']}" no longer exists.');

        final int currentStock = (menuSnap.data() as Map<String, dynamic>?)?['stock'] ?? 0;
        final int orderQty = item['quantity'];
        if (currentStock < orderQty) throw Exception('Insufficient stock for ${item['name']}.');

        // Queue the update (Write)
        transaction.update(menuSnap.reference, {'stock': currentStock - orderQty});
      }

      // 3. Final Write: Create the Order Document
      final orderRef = _firestore.collection('orders').doc();
      transaction.set(orderRef, {
        'userId': userId,
        'items': items,
        'totalPrice': totalPrice,
        'status': 'pending',
        'cafeteria': cafeteria,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }


  /// SUBMITS A RATING and performs AGGREGATION.
  Future<void> submitItemReview({
    required String orderId,
    required String userId,
    required String userName,
    required String menuItemId,
    required double rating,
    required String comment,
  }) async {
    return _firestore.runTransaction((transaction) async {
      // 1. Validation: Prevent duplicate ratings for the same item in the same order
      final reviewQuery = _firestore.collection('reviews')
          .where('orderId', isEqualTo: orderId)
          .where('menuItemId', isEqualTo: menuItemId)
          .limit(1);
      
      final existingReviews = await reviewQuery.get();
      if (existingReviews.docs.isNotEmpty) {
        throw Exception('You have already reviewed this item for this order.');
      }

      // 2. READ PHASE: Fetch menu item snapshot
      final menuRef = _firestore.collection('menu').doc(menuItemId);
      final menuSnap = await transaction.get(menuRef);
      if (!menuSnap.exists) throw Exception('Item no longer exists.');

      // 3. WRITE PHASE:
      
      // A. Create Review Document
      final reviewRef = _firestore.collection('reviews').doc();
      transaction.set(reviewRef, {
        'userId': userId,
        'userName': userName,
        'orderId': orderId,
        'menuItemId': menuItemId,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // B. Update Menu Item stats
      final data = menuSnap.data() as Map<String, dynamic>;
      final double currentTotalValue = (data['totalRatingValue'] ?? 0.0).toDouble();
      final int currentCount = data['totalRatings'] ?? 0;
      
      final double newTotalValue = currentTotalValue + rating;
      final int newCount = currentCount + 1;
      final double newAverage = newTotalValue / newCount;

      transaction.update(menuRef, {
        'totalRatingValue': newTotalValue,
        'totalRatings': newCount,
        'averageRating': newAverage,
      });

      // C. Optional: Mark order as partially rated (could be more complex, keeping it simple)
      final orderRef = _firestore.collection('orders').doc(orderId);
      transaction.update(orderRef, {'isRated': true});
    });
  }

  /// Fetches reviews for a specific menu item.
  Stream<List<Map<String, dynamic>>> getItemReviewsStream(String menuItemId) {
    return _firestore
        .collection('reviews')
        .where('menuItemId', isEqualTo: menuItemId)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  /// Returns an Aggregation Query for counting orders efficiently.
  /// (Optimized for performance and cost)
  AggregateQuery getOrderCountQuery(String uid) {
    return _firestore.collection('orders').where('userId', isEqualTo: uid).count();
  }
}
