import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/order_model.dart';
import '../models/pending_order_model.dart';
import '../services/firestore_service.dart';
import '../services/sync_service.dart';

class OrderViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Exposes stream of orders for the current user and cafeteria.
  Stream<List<OrderModel>> userOrdersStream(String uid, String cafeteria) {
    return _firestoreService.getUserOrdersStream(uid, cafeteria).map((list) {
      return list.map((map) => OrderModel.fromMap(map, map['id'])).toList();
    });
  }

  Stream<List<OrderModel>> adminOrdersStream(String cafeteria) {
    return _firestoreService.getAllOrdersStream(cafeteria).map((list) {
      final orders = list.map((map) => OrderModel.fromMap(map, map['id'])).toList();
      orders.sort((a, b) {
        if (a.status == 'pending' && b.status != 'pending') return -1;
        if (b.status == 'pending' && a.status != 'pending') return 1;
        return b.createdAt.compareTo(a.createdAt); // newest first
      });
      return orders;
    });
  }

  /// Places an order via Firestore Transaction.
  /// If offline, queues the order locally.
  Future<bool> checkout({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double totalPrice,
    required String cafeteria,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Check Connectivity
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        // Queue Offline
        await SyncService().queueOrder(PendingOrder(
          userId: userId,
          items: items,
          totalPrice: totalPrice,
          cafeteria: cafeteria,
          createdAt: DateTime.now(),
        ));
        _errorMessage = 'Offline: Order queued for sync.';
        return true;
      }

      // 2. Online: Place Order
      await _firestoreService.placeOrder(
        userId: userId,
        items: items,
        totalPrice: totalPrice,
        cafeteria: cafeteria,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates status of an existing order.
  Future<void> updateStatus(String orderId, String newStatus) async {
    try {
      await _firestoreService.updateOrderStatus(orderId, newStatus);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Submits rating for a specific item in an order.
  Future<bool> submitItemReview({
    required String orderId,
    required String userId,
    required String userName,
    required String menuItemId,
    required double rating,
    required String comment,
  }) async {
    _isLoading = true;
    notifyListeners();
 
    try {
      await _firestoreService.submitItemReview(
        orderId: orderId,
        userId: userId,
        userName: userName,
        menuItemId: menuItemId,
        rating: rating,
        comment: comment,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  /// Fetches total order count for a user efficiently using Firestore Aggregation.
  Future<int> getOrderCount(String uid) async {
    try {
      final aggregateQuery = _firestoreService.getOrderCountQuery(uid);
      final snapshot = await aggregateQuery.get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
