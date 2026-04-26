import 'package:hive/hive.dart';

part 'pending_order_model.g.dart';

@HiveType(typeId: 1)
class PendingOrder extends HiveObject {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final List<Map<dynamic, dynamic>> items;

  @HiveField(2)
  final double totalPrice;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final String cafeteria;

  /// 'pending_sync' | 'failed'
  @HiveField(5)
  String syncStatus;

  PendingOrder({
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.createdAt,
    required this.cafeteria,
    this.syncStatus = 'pending_sync',
  });
}
