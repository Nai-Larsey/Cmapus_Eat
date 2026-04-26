import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';
import '../views/auth/login_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final orderVM = context.read<OrderViewModel>();
    
    final String email = authVM.user?.email ?? 'user@example.com';
    final String initial = email.isNotEmpty ? email[0].toUpperCase() : 'U';
    final bool isAdmin = authVM.isAdmin;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Account Profile', 
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // 1. User Identity Section
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: isAdmin 
                      ? const Color(0xFFFFD700).withValues(alpha: 0.1) 
                      : Colors.blue.withValues(alpha: 0.1),
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: isAdmin ? const Color(0xFFB8860B) : Colors.blue[800],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    email,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                  ),
                  const SizedBox(height: 8),
                  
                  // 2. Role Badge (Styled Chip)
                  Chip(
                    label: Text(
                      isAdmin ? 'CAFETERIA ADMIN' : 'STUDENT',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    backgroundColor: isAdmin ? const Color(0xFFB8860B) : Colors.blue[600],
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 3. Statistics Section (Aggregation Queries)
            _buildSectionHeader('Your Activity'),
            const SizedBox(height: 12),
            FutureBuilder<int>(
              future: orderVM.getOrderCount(authVM.user?.uid ?? ''),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildStatCard('Calculating orders...', Icons.shopping_bag_outlined);
                }
                
                final count = snapshot.data ?? 0;
                if (count == 0) {
                  return _buildEmptyState();
                }

                return _buildStatCard(
                  'Total Orders: $count',
                  Icons.shopping_bag_outlined,
                  subtitle: 'Thank you for choosing Valley CampusEats!',
                );
              },
            ),

            const SizedBox(height: 32),

            // 4. Settings & Utility
            _buildSectionHeader('Preferences'),
            const SizedBox(height: 12),
            _buildSettingsTile(Icons.history, 'Order History', () {
              // Navigation handled by wrapper usually, but can pop back
              Navigator.pop(context);
            }),
            _buildSettingsTile(Icons.help_outline, 'Help & Support', () {}),
            _buildSettingsTile(Icons.description_outlined, 'Terms of Service', () {}),

            const SizedBox(height: 40),

            // 5. Logout Button (Marwako Red)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _handleLogout(context, authVM),
                icon: const Icon(Icons.logout),
                label: const Text('LOGOUT', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F), // Marwako Red
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, IconData icon, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: const Color(0xFFD32F2F)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                if (subtitle != null)
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
      ),
      child: const Column(
        children: [
          Icon(Icons.restaurant_menu, color: Colors.orange, size: 40),
          SizedBox(height: 12),
          Text(
            "You haven't placed any orders yet.",
            style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
          ),
          SizedBox(height: 4),
          Text(
            'Time for lunch?',
            style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontFamily: 'Poppins')),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _handleLogout(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out of Valley CampusEats?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              await authVM.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginView()),
                  (route) => false,
                );
              }
            },
            child: const Text('LOGOUT', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
