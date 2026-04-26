import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

/// Plan B: In-App Watchman
/// This service listens to Firestore changes while the app is active
/// and triggers local notifications. This replaces Cloud Functions for
/// developers on the Firebase Free (Spark) plan.
class WatchmanService {
  static final WatchmanService _instance = WatchmanService._internal();
  factory WatchmanService() => _instance;
  WatchmanService._internal();

  StreamSubscription? _orderSubscription;
  final Set<String> _notifiedOrders = {};

  /// Starts listening to orders for a specific user.
  /// Notifies them when status becomes 'ready'.
  void startWatchingUserOrders(String uid) {
    _orderSubscription?.cancel();

    _orderSubscription = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final data = change.doc.data() as Map<String, dynamic>;
          final status = data['status'] as String?;
          final orderId = change.doc.id;

          if (status == 'ready' && !_notifiedOrders.contains(orderId)) {
            _notifiedOrders.add(orderId);
            NotificationService().showInstantNotification(
              title: 'Order Ready! 🍔',
              body: 'Your meal is hot and ready for pickup!',
            );
          }
        }
      }
    });
  }

  /// Starts listening for NEW orders (for Admins).
  void startWatchingAdminOrders(String cafeteria) {
    _orderSubscription?.cancel();

    // Use a simple query without orderBy to avoid index requirements
    _orderSubscription = FirebaseFirestore.instance
        .collection('orders')
        .where('cafeteria', isEqualTo: cafeteria)
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>;
          final createdAt = data['createdAt'] as Timestamp?;

          // Only notify for orders placed in the last 60 seconds (not initial load)
          if (createdAt != null &&
              DateTime.now().difference(createdAt.toDate()).inSeconds < 60) {
            NotificationService().showInstantNotification(
              title: 'New Order Received! 📥',
              body: 'A new order has been placed in $cafeteria.',
            );
          }
        }
      }
    });
  }

  void stop() {
    _orderSubscription?.cancel();
    _notifiedOrders.clear();
  }
}
