import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';

class MenuService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns a real-time stream of menu items filtered by cafeteria and optionally by category.
  Stream<List<MenuItem>> getMenuItemsStream(String cafeteria, {String? category}) {
    Query query = _firestore.collection('menu').where('cafeteria', isEqualTo: cafeteria);
    
    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    
    // Note: To avoid composite index requirements for every category combination,
    // we let the client handle complex sorting or rely on simple ordering.
    return query
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs.map((doc) {
        return MenuItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      
      // Sort items locally to avoid needing multiple composite indexes in Firestore
      items.sort((a, b) => a.name.compareTo(b.name));
      return items;
    });
  }

  /// Adds a new menu item.
  Future<void> addMenuItem(MenuItem item) async {
    try {
      await _firestore.collection('menu').add(item.toMap());
    } catch (e) {
      throw Exception('Failed to add menu item: $e');
    }
  }

  /// Updates an existing menu item.
  Future<void> updateMenuItem(MenuItem item) async {
    try {
      await _firestore.collection('menu').doc(item.id).update(item.toMap());
    } catch (e) {
      throw Exception('Failed to update menu item: $e');
    }
  }

  /// Deletes a menu item.
  Future<void> deleteMenuItem(String id) async {
    try {
      await _firestore.collection('menu').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete menu item: $e');
    }
  }

  /// Specialized method for stock updates (e.g., after an order).
  Future<void> updateStock(String id, int newStock) async {
    try {
      await _firestore.collection('menu').doc(id).update({
        'stock': newStock,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update stock: $e');
    }
  }
}
