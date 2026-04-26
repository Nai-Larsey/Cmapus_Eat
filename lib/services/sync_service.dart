import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/utils/app_logger.dart';
import '../models/pending_order_model.dart';
import '../services/firestore_service.dart';

class SyncService {
  final FirestoreService _firestoreService = FirestoreService();
  static const String _boxName = 'pendingOrdersBox';

  // Broadcast stream so multiple listeners can subscribe
  final ValueNotifier<int> failedCount = ValueNotifier(0);

  /// Initializes connectivity listener and triggers sync when online.
  void initialize() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (!results.contains(ConnectivityResult.none)) {
        AppLogger.info('Network restored. Attempting to sync orders...');
        syncOrders();
      }
    });
  }

  /// Attempts to submit all pending orders from the local Hive queue.
  /// On success: deletes from queue.
  /// On stock conflict: marks syncStatus = 'failed' so UI shows error.
  Future<void> syncOrders() async {
    final box = Hive.box<PendingOrder>(_boxName);
    if (box.isEmpty) return;

    // Only process orders that haven't already failed
    final List<PendingOrder> pending = box.values
        .where((o) => o.syncStatus == 'pending_sync')
        .toList();

    int failureCount = 0;

    for (final order in pending) {
      try {
        // Use server timestamp for the synced order (not the offline timestamp)
        await _firestoreService.placeOrder(
          userId: order.userId,
          items: order.items.map((i) => Map<String, dynamic>.from(i)).toList(),
          totalPrice: order.totalPrice,
          cafeteria: order.cafeteria,
          // Note: placeOrder uses FieldValue.serverTimestamp() internally
        );
        // ✅ Success — remove from local queue
        await order.delete();
        AppLogger.info('Offline order synced successfully.');
      } catch (e) {
        final errorMsg = e.toString().toLowerCase();
        // Detect stock conflict vs generic network error
        final bool isStockConflict = errorMsg.contains('out of stock') ||
            errorMsg.contains('insufficient stock') ||
            errorMsg.contains('stock');

        if (isStockConflict) {
          // ❌ Conflict — mark as failed so user knows to review cart
          order.syncStatus = 'failed';
          await order.save();
          failureCount++;
          AppLogger.error('Sync conflict (stock): order marked as failed', e);
        } else {
          // Network/transient error — leave as pending_sync to retry next time
          AppLogger.error('Sync failed (transient), will retry: ', e);
        }
      }
    }

    // Update the failed count notifier so UI can react
    final int totalFailed = box.values.where((o) => o.syncStatus == 'failed').length;
    failedCount.value = totalFailed;
    if (failureCount > 0) {
      AppLogger.info('$failureCount order(s) failed sync due to stock conflicts.');
    }
  }

  /// Queues an order locally when offline.
  Future<void> queueOrder(PendingOrder order) async {
    final box = Hive.box<PendingOrder>(_boxName);
    await box.add(order);
    AppLogger.info('Order queued locally for later sync.');
  }

  /// Returns how many orders are waiting to sync.
  int get pendingCount {
    final box = Hive.box<PendingOrder>(_boxName);
    return box.values.where((o) => o.syncStatus == 'pending_sync').length;
  }

  /// Clears a specific failed order from the queue (e.g., user discards it).
  Future<void> discardFailedOrder(PendingOrder order) async {
    await order.delete();
    final box = Hive.box<PendingOrder>(_boxName);
    failedCount.value = box.values.where((o) => o.syncStatus == 'failed').length;
  }
}
