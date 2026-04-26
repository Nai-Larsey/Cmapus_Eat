import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../services/menu_service.dart';
import '../services/storage_service.dart';

class MenuViewModel extends ChangeNotifier {
  final MenuService _menuService = MenuService();
  final StorageService _storageService = StorageService();
  StreamSubscription<List<MenuItem>>? _menuSubscription;

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<MenuItem> _allMenuItems = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  RangeValues _priceRange = const RangeValues(0, 200);
  Timer? _debounceTimer;

  String _currentCafeteria = '';

  List<MenuItem> get filteredItems {
    return _allMenuItems.where((item) {
      // 1. Search Query Filter (Name & Description)
      final matchesSearch = _searchQuery.isEmpty || 
                            item.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      // 2. Category Filter
      final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
      
      // 3. Price Range Filter
      final matchesPrice = item.price >= _priceRange.start && item.price <= _priceRange.end;
      
      return matchesSearch && matchesCategory && matchesPrice;
    }).toList();
  }

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  RangeValues get priceRange => _priceRange;

  /// Checks if any filters are currently applied (excluding 'All' category)
  bool get hasActiveFilters => 
      _searchQuery.isNotEmpty || 
      _selectedCategory != 'All' || 
      _priceRange.start > 0 || 
      _priceRange.end < 200;

  /// Initializes the menu stream for a specific cafeteria location.
  void initialize(String cafeteria) {
    _currentCafeteria = cafeteria;
    _listenToMenuStream();
  }
  
  void _listenToMenuStream() {
    _menuSubscription?.cancel();
    _setLoading(true);
    // Fetch ALL items for this cafeteria to enable local filtering
    _menuSubscription = _menuService.getMenuItemsStream(_currentCafeteria).listen((items) {
      _allMenuItems = items;
      _setLoading(false);
      notifyListeners();
    }, onError: (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _menuSubscription?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void setSearchQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void setCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void setPriceRange(RangeValues values) {
    _priceRange = values;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _priceRange = const RangeValues(0, 200);
    notifyListeners();
  }

  /// Adds a new menu item with optional image upload and cafeteria assignment.
  Future<bool> addMenuItem({
    required String name,
    required double price,
    required String description,
    required String category,
    required int stock,
    required String cafeteria,
    File? imageFile,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await _storageService.uploadMenuImage(imageFile);
      }

      final newItem = MenuItem(
        id: '', 
        name: name,
        price: price,
        description: description,
        imageUrl: imageUrl,
        category: category,
        stock: stock,
        cafeteria: cafeteria,
      );

      await _menuService.addMenuItem(newItem);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing menu item.
  Future<bool> updateMenuItem({
    required MenuItem originalItem,
    String? name,
    double? price,
    String? description,
    String? category,
    int? stock,
    File? newImageFile,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      String imageUrl = originalItem.imageUrl;
      if (newImageFile != null) {
        imageUrl = await _storageService.uploadMenuImage(newImageFile);
        if (originalItem.imageUrl.isNotEmpty) {
          await _storageService.deleteImage(originalItem.imageUrl);
        }
      }

      final updatedItem = MenuItem(
        id: originalItem.id,
        name: name ?? originalItem.name,
        price: price ?? originalItem.price,
        description: description ?? originalItem.description,
        imageUrl: imageUrl,
        category: category ?? originalItem.category,
        stock: stock ?? originalItem.stock,
        cafeteria: originalItem.cafeteria, // Retain cafeteria
      );

      await _menuService.updateMenuItem(updatedItem);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes a menu item and its associated image.
  Future<bool> deleteMenuItem(MenuItem item) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      if (item.imageUrl.isNotEmpty) {
        await _storageService.deleteImage(item.imageUrl);
      }
      await _menuService.deleteMenuItem(item.id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
