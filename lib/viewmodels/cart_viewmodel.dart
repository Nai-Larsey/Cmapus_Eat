import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';

class CartViewModel extends ChangeNotifier {
  static const String _boxName = 'shopping_cart';
  Box<CartItem>? _cartBox;

  CartViewModel() {
    _initHive();
  }

  Future<void> _initHive() async {
    _cartBox = Hive.box<CartItem>(_boxName);
    notifyListeners();
  }

  // Getters
  List<CartItem> get cartItems => _cartBox?.values.toList() ?? [];
  
  double get totalAmount {
    return cartItems.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Adds an item to the cart or increments quantity if it exists.
  Future<void> addToCart(MenuItem menuItem) async {
    if (_cartBox == null) return;

    final existingItemIndex = cartItems.indexWhere((item) => item.id == menuItem.id);

    if (existingItemIndex != -1) {
      final existingItem = cartItems[existingItemIndex];
      existingItem.quantity += 1;
      await existingItem.save();
    } else {
      final newItem = CartItem(
        id: menuItem.id,
        name: menuItem.name,
        price: menuItem.price,
        imageUrl: menuItem.imageUrl,
      );
      await _cartBox!.add(newItem);
    }
    notifyListeners();
  }

  /// Increments item quantity.
  Future<void> incrementQuantity(CartItem item) async {
    item.quantity += 1;
    await item.save();
    notifyListeners();
  }

  /// Decrements item quantity or removes if quantity becomes 0.
  Future<void> decrementQuantity(CartItem item) async {
    if (item.quantity > 1) {
      item.quantity -= 1;
      await item.save();
    } else {
      await item.delete();
    }
    notifyListeners();
  }

  /// Removes item from cart completely.
  Future<void> removeItem(CartItem item) async {
    await item.delete();
    notifyListeners();
  }

  /// Clears the entire cart (e.g., after successful order).
  Future<void> clearCart() async {
    await _cartBox?.clear();
    notifyListeners();
  }
}
