import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/menu_item_model.dart';
import '../../viewmodels/menu_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../services/seed_service.dart';
import 'admin_orders_view.dart';
import '../profile_view.dart';

class AdminMenuView extends StatelessWidget {
  const AdminMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final menuVM = context.watch<MenuViewModel>();
    final authVM = context.read<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('${authVM.cafeteria} Admin', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Orders',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminOrdersView()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_upload_outlined),
            tooltip: 'Seed Menu',
            onPressed: () => _confirmSeed(context, authVM),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
            tooltip: 'Clear Menu',
            onPressed: () => _confirmClearMenu(context, menuVM, authVM),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileView()),
            ),
          ),
        ],
      ),
      body: menuVM.filteredItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No menu items. Tap + to add or use Seed.', 
                    style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: menuVM.filteredItems.length,
              itemBuilder: (context, index) {
                final item = menuVM.filteredItems[index];
                return _AdminItemCard(
                  item: item,
                  onEdit: () => _showItemDialog(context, menuVM, authVM, item: item),
                  onDelete: () => _confirmDelete(context, menuVM, item),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemDialog(context, menuVM, authVM),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
        backgroundColor: const Color(0xFFD32F2F), // Marwako Red
      ),
    );
  }

  void _confirmClearMenu(BuildContext context, MenuViewModel vm, AuthViewModel auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Items?'),
        content: Text('This will delete EVERY menu item for ${auth.cafeteria}. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.of(context);
              // Implementation of bulk delete in VM would be better, 
              // but we can loop for now or add to VM later.
              int deleted = 0;
              for (var item in vm.filteredItems) {
                await vm.deleteMenuItem(item);
                deleted++;
              }
              messenger.showSnackBar(SnackBar(content: Text('✅ $deleted items cleared.')));
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmSeed(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seed Menu Data'),
        content: const Text(
          'Ensure your menu is empty before seeding to avoid duplicates.\n\n'
          'This will add 23 sample items for your campus.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              Navigator.pop(ctx);
              await SeedService().seedMenuData(targetCafeteria: authVM.cafeteria);
            },
            child: const Text('Seed Now'),
          ),
        ],
      ),
    );
  }

  void _showItemDialog(BuildContext context, MenuViewModel vm, AuthViewModel auth, {MenuItem? item}) {
    final isEditing = item != null;
    final nameController = TextEditingController(text: item?.name);
    final priceController = TextEditingController(text: item?.price.toString());
    final descController = TextEditingController(text: item?.description);
    final stockController = TextEditingController(text: item?.stock.toString());
    String selectedCategory = item?.category ?? 'Main Dish';
    File? imageFile;
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEditing ? 'Edit Item' : 'New Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isUploading) const LinearProgressIndicator(),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (pickedFile != null) setState(() => imageFile = File(pickedFile.path));
                  },
                  child: Container(
                    height: 120, width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      image: imageFile != null
                          ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover)
                          : (isEditing && item.imageUrl.isNotEmpty)
                              ? DecorationImage(
                                  image: item.imageUrl.startsWith('assets/') 
                                      ? AssetImage(item.imageUrl) as ImageProvider 
                                      : NetworkImage(item.imageUrl), 
                                  fit: BoxFit.cover)
                              : null,
                    ),
                    child: (imageFile == null && (!isEditing || item.imageUrl.isEmpty))
                        ? const Icon(Icons.add_a_photo, color: Colors.grey)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price (GHS)'), keyboardType: TextInputType.number),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
                TextField(controller: stockController, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  items: ['Breakfast', 'Rice Dishes', 'Swallow', 'Proteins', 'Snacks', 'Drinks']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val!),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                setState(() => isUploading = true);
                final success = isEditing
                  ? await vm.updateMenuItem(
                      originalItem: item, // Removed unnecessary !
                      name: nameController.text,
                      price: double.tryParse(priceController.text),
                      description: descController.text,
                      category: selectedCategory,
                      stock: int.tryParse(stockController.text),
                      newImageFile: imageFile,
                    )
                  : await vm.addMenuItem(
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      description: descController.text,
                      category: selectedCategory,
                      stock: int.tryParse(stockController.text) ?? 0,
                      cafeteria: auth.cafeteria,
                      imageFile: imageFile,
                    );
                if (success) {
                  if (context.mounted) Navigator.pop(context);
                } else {
                  setState(() => isUploading = false);
                }
              },
              child: Text(isEditing ? 'Update' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, MenuViewModel vm, MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete ${item.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await vm.deleteMenuItem(item);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AdminItemCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminItemCard({required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                item.imageUrl.isNotEmpty
                  ? (item.imageUrl.startsWith('assets/')
                      ? Image.asset(item.imageUrl, fit: BoxFit.cover)
                      : Image.network(item.imageUrl, fit: BoxFit.cover))
                  : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey)),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: item.stock > 5 ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Stock: ${item.stock}', 
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), 
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('GHS ${item.price.toStringAsFixed(2)}', 
                  style: const TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                      onPressed: onEdit,
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                      onPressed: onDelete,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
