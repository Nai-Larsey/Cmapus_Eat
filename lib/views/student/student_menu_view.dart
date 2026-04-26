import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/menu_item_model.dart';
import '../../viewmodels/menu_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'cart_view.dart';
import 'order_history_view.dart';
import 'food_details_view.dart';
import '../profile_view.dart';
import '../admin/admin_menu_view.dart';
import '../../core/constants/app_colors.dart';

class StudentMenuView extends StatefulWidget {
  const StudentMenuView({super.key});

  @override
  State<StudentMenuView> createState() => _StudentMenuViewState();
}

class _StudentMenuViewState extends State<StudentMenuView> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentCarouselIndex = 0;
  Timer? _carouselTimer;
  bool _isFilterVisible = false;

  final List<Map<String, String>> _heroBanners = [
    {
      'title': 'Jollof Rice & Fried Chicken',
      'image': 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&q=80&w=1000',
      'subtitle': 'The classic favorite, extra spicy!',
    },
    {
      'title': 'Marwako Shawarma',
      'image': 'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&q=80&w=1000',
      'subtitle': 'Juicy, tender, and packed with flavor.',
    },
    {
      'title': 'Grilled Tilapia & Banku',
      'image': 'https://images.unsplash.com/photo-1599321955726-e048426508da?auto=format&fit=crop&q=80&w=1000',
      'subtitle': 'Freshly grilled to perfection.',
    },
  ];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.restaurant_menu},
    {'name': 'Breakfast', 'icon': Icons.bakery_dining},
    {'name': 'Rice Dishes', 'icon': Icons.rice_bowl},
    {'name': 'Swallow', 'icon': Icons.soup_kitchen},
    {'name': 'Proteins', 'icon': Icons.set_meal},
    {'name': 'Drinks', 'icon': Icons.local_drink},
  ];

  @override
  void initState() {
    super.initState();
    _startCarouselTimer();
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        _currentCarouselIndex = (_currentCarouselIndex + 1) % _heroBanners.length;
        _pageController.animateToPage(
          _currentCarouselIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final isAdmin = authVM.isAdmin;
    
    // Layout builder to determine screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 900 ? 4 : (screenWidth > 600 ? 3 : 2);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: isAdmin ? const Color(0xFF1E1E1E) : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  // Drawer Icon
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: Icon(Icons.menu, color: isAdmin ? Colors.white : Colors.black),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Logo
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'CampusEats',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            color: isAdmin ? AppColors.accent : AppColors.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (isAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ADMIN DASHBOARD',
                              style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // Search Bar (Hidden on very small screens, or expanded)
                  if (screenWidth > 400)
                    Expanded(
                      flex: 3,
                      child: Consumer<MenuViewModel>(
                        builder: (context, vm, child) => Container(
                          height: 45,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isAdmin ? Colors.white.withValues(alpha: 0.1) : Colors.grey[100],
                            borderRadius: BorderRadius.circular(25),
                            border: vm.hasActiveFilters ? Border.all(color: AppColors.primary, width: 2) : null,
                          ),
                          child: TextField(
                            onChanged: (val) => vm.setSearchQuery(val),
                            style: TextStyle(color: isAdmin ? Colors.white : Colors.black),
                            decoration: InputDecoration(
                              hintText: 'Search food...',
                              hintStyle: TextStyle(color: isAdmin ? Colors.grey[400] : Colors.grey),
                              prefixIcon: Icon(Icons.search, color: isAdmin ? Colors.grey[400] : Colors.grey),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isFilterVisible ? Icons.filter_list_off : Icons.filter_list,
                                  color: vm.hasActiveFilters ? AppColors.primary : Colors.grey,
                                ),
                                onPressed: () => setState(() => _isFilterVisible = !_isFilterVisible),
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                  // Cart Icon
                  Consumer<CartViewModel>(
                    builder: (context, cartVM, child) => Badge(
                      label: Text('${cartVM.totalItems}'),
                      isLabelVisible: cartVM.totalItems > 0,
                      backgroundColor: AppColors.primary,
                      offset: const Offset(-4, 4),
                      child: IconButton(
                        icon: Icon(Icons.shopping_bag_outlined, color: isAdmin ? Colors.white : Colors.black),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CartView()),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      drawer: _buildDrawer(context, authVM, isAdmin),
      body: CustomScrollView(
        slivers: [
          // Filter Panel (Animated)
          SliverToBoxAdapter(
            child: Consumer<MenuViewModel>(
              builder: (context, vm, child) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: _isFilterVisible ? 120 : 0,
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Price Range: GHS ${vm.priceRange.start.round()} - ${vm.priceRange.end.round()}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          TextButton(
                            onPressed: vm.resetFilters,
                            child: const Text('Reset All', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                      RangeSlider(
                        values: vm.priceRange,
                        min: 0,
                        max: 200,
                        divisions: 40,
                        activeColor: AppColors.primary,
                        labels: RangeLabels(
                          'GHS ${vm.priceRange.start.round()}',
                          'GHS ${vm.priceRange.end.round()}',
                        ),
                        onChanged: (values) => vm.setPriceRange(values),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Hero Carousel
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
              child: SizedBox(
                height: 220,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _heroBanners.length,
                  onPageChanged: (idx) {
                    setState(() {
                      _currentCarouselIndex = idx;
                    });
                  },
                  itemBuilder: (context, index) {
                    final banner = _heroBanners[index];
                    return AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) {
                        double value = 1.0;
                        if (_pageController.position.haveDimensions) {
                          value = _pageController.page! - index;
                          value = (1 - (value.abs() * 0.2)).clamp(0.8, 1.0);
                        }
                        return Center(
                          child: SizedBox(
                            height: Curves.easeOut.transform(value) * 220,
                            width: Curves.easeOut.transform(value) * screenWidth * 0.9,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          image: DecorationImage(
                            image: NetworkImage(banner['image']!),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                banner['title']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner['subtitle']!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {}, // Action to scroll down or select category
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                                  minimumSize: const Size(0, 36),
                                ),
                                child: const Text('Order Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Horizontal Category Bar
          SliverToBoxAdapter(
            child: Consumer<MenuViewModel>(
              builder: (context, vm, child) => Container(
                height: 100,
                margin: const EdgeInsets.only(bottom: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = vm.selectedCategory == cat['name'];
                    
                    return GestureDetector(
                      onTap: () => vm.setCategory(cat['name']),
                      child: Container(
                        margin: const EdgeInsets.only(right: 16),
                        child: Column(
                          children: [
                            Container(
                              height: 64,
                              width: 64,
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  if (isSelected)
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  else
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: Icon(
                                cat['icon'],
                                color: isSelected ? Colors.white : AppColors.primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cat['name'],
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? Colors.black : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Menu Grid
          Consumer<MenuViewModel>(
            builder: (context, vm, child) {
              final items = vm.filteredItems;

              if (items.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5)),
                            ],
                          ),
                          child: Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                        ),
                        const SizedBox(height: 24),
                        Text('No matches found', style: TextStyle(color: Colors.grey[800], fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
                        const SizedBox(height: 8),
                        Text('Try adjusting your filters or price range.', style: TextStyle(color: Colors.grey[500], fontSize: 14, fontFamily: 'Poppins')),
                        const SizedBox(height: 24),
                        if (vm.hasActiveFilters)
                          ElevatedButton.icon(
                            onPressed: vm.resetFilters,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Clear All Filters'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }

              // Group items by category
              final Map<String, List<MenuItem>> groupedItems = {};
              for (var item in items) {
                groupedItems.putIfAbsent(item.category, () => []).add(item);
              }

              final List<Widget> slivers = [];
              for (final category in groupedItems.keys) {
                // Category Sticky Header
                slivers.add(
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 24.0, bottom: 8.0),
                      child: Text(
                        category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 1.2,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                );

                // Category Grid
                slivers.add(
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.75, // Adjust card proportion
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = groupedItems[category]![index];
                          return _MenuGridCard(item: item);
                        },
                        childCount: groupedItems[category]!.length,
                      ),
                    ),
                  ),
                );
              }

              return SliverMainAxisGroup(slivers: slivers);
            },
          ),
          
          // Bottom Padding
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthViewModel authVM, bool isAdmin) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: isAdmin ? const Color(0xFF1E1E1E) : AppColors.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: isAdmin ? const Color(0xFF1E1E1E) : AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    authVM.currentUserModel?.name ?? 'Guest User',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'Poppins', fontWeight: FontWeight.bold),
                  ),
                  Text(
                    authVM.user?.email ?? '',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('My Profile', style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Order History', style: TextStyle(fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderHistoryView()));
              },
            ),
            if (isAdmin) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: AppColors.accent),
                title: const Text('Manage Menu', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminMenuView()));
                },
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red, fontFamily: 'Poppins')),
              onTap: () {
                Navigator.pop(context);
                authVM.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuGridCard extends StatelessWidget {
  final MenuItem item;

  const _MenuGridCard({required this.item});

  @override
  Widget build(BuildContext context) {
    // Determine the image to show. Use high quality placeholders if the item doesn't have an image.
    String imageUrl = item.imageUrl;
    if (imageUrl.isEmpty) {
      // Provide intelligent fallback images based on name/category
      final name = item.name.toLowerCase();
      if (name.contains('jollof') || name.contains('rice')) {
        imageUrl = 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&q=60&w=600';
      } else if (name.contains('chicken') || name.contains('wings')) {
        imageUrl = 'https://images.unsplash.com/photo-1569058242253-92a9c755a0ec?auto=format&fit=crop&q=60&w=600';
      } else if (name.contains('burger')) {
        imageUrl = 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=60&w=600';
      } else if (name.contains('pizza')) {
        imageUrl = 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&q=60&w=600';
      } else {
        imageUrl = 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&q=60&w=600';
      }
    }

    final bool isOutOfStock = item.stock <= 0;
    
    // Time-based blurring logic: Blur Breakfast past 11:00 AM
    final now = DateTime.now();
    final bool isBreakfastOver = item.category.toLowerCase() == 'breakfast' && now.hour >= 11;
    final bool shouldBlur = isOutOfStock || isBreakfastOver;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => FoodDetailsView(item: item)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Image Section
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: shouldBlur ? 3.0 : 0.0,
                      sigmaY: shouldBlur ? 3.0 : 0.0,
                    ),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        isOutOfStock ? Colors.grey : Colors.transparent,
                        BlendMode.saturation,
                      ),
                      child: imageUrl.startsWith('assets/')
                          ? Image.asset(
                              imageUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.restaurant, color: Colors.grey),
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  color: Colors.white,
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.restaurant, color: Colors.grey),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              
              // Bottom Details Section
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title and Rating
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isOutOfStock ? Colors.grey[600] : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (isOutOfStock)
                            Text(
                              'Out of Stock',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red[700]),
                            )
                          else if (isBreakfastOver)
                            const Text(
                              'Breakfast is over',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange),
                            )
                          else
                            Text(
                              'In Stock: ${item.stock}',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green[700]),
                            ),
                        ],
                      ),
                      
                      // Rating Display
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            item.averageRating.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${item.totalRatings})',
                            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                      
                      // Description
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: Colors.grey[500],
                          height: 1.2,
                        ),
                      ),
                      
                      // Price and Add Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'GHS ${item.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isOutOfStock ? Colors.grey : AppColors.primary,
                            ),
                          ),
                          GestureDetector(
                            onTap: (!isOutOfStock && !isBreakfastOver) ? () {
                              context.read<CartViewModel>().addToCart(item);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${item.name} added to cart'),
                                  backgroundColor: AppColors.primary,
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                            } : null,
                            child: Container(
                              decoration: BoxDecoration(
                                color: (!isOutOfStock && !isBreakfastOver) ? AppColors.primary : Colors.grey[300],
                                shape: BoxShape.circle,
                                boxShadow: (!isOutOfStock && !isBreakfastOver) ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ] : null,
                              ),
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // Breakfast Over Overlay Badge
          if (isBreakfastOver && !isOutOfStock)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Past 11 AM',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
          // Out of stock overlay
          if (isOutOfStock)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'OUT OF STOCK',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
}

