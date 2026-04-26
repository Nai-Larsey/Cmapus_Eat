import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double totalPrice;
  final String status; // pending, preparing, ready, completed
  final String cafeteria; // Added for location support
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.cafeteria,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      items: (map['items'] as List? ?? [])
          .map((item) => OrderItem.fromMap(item))
          .toList(),
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      cafeteria: map['cafeteria'] ?? 'Oyibi',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
      'status': status,
      'cafeteria': cafeteria,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String menuItemId; // Link to the original item

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.menuItemId,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0.0).toDouble(),
      menuItemId: map['menuItemId'] ?? map['id'] ?? '', // Fallback for safety
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'menuItemId': menuItemId,
    };
  }
}
