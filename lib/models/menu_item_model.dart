import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItem {
  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final int stock;
  final String category;
  final String cafeteria; // Added for location-based support
  final double averageRating;
  final int totalRatings;
  final double totalRatingValue; // New field for atomic updates
  final DateTime? createdAt;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.stock,
    required this.category,
    required this.cafeteria,
    this.averageRating = 0.0,
    this.totalRatings = 0,
    this.totalRatingValue = 0.0,
    this.createdAt,
  });

  factory MenuItem.fromMap(Map<String, dynamic> data, String id) {
    return MenuItem(
      id: id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      stock: data['stock'] ?? 0,
      category: data['category'] ?? 'General',
      cafeteria: data['cafeteria'] ?? 'Oyibi',
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
      totalRatingValue: (data['totalRatingValue'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'stock': stock,
      'category': category,
      'cafeteria': cafeteria,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'totalRatingValue': totalRatingValue,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }
}
