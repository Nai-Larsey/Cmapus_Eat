import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/menu_viewmodel.dart';
import '../viewmodels/connectivity_viewmodel.dart';
import 'auth/login_view.dart';
import 'admin/admin_menu_view.dart';
import 'student/student_menu_view.dart';
import '../services/seed_service.dart';
import '../services/watchman_service.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String? _lastInitializedCafeteria;

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();

    // 1. Handle Loading State (Initial Auth Check + Role Fetching)
    if (authVM.isLoading || authVM.isRoleLoading) {
      return const LoadingScreen();
    }

    // 2. No user logged in
    if (authVM.user == null) {
      _lastInitializedCafeteria = null; // Reset on logout
      return const LoginView();
    }

    // 3. Initialize Menu if not done for this cafeteria
    if (_lastInitializedCafeteria != authVM.cafeteria && !authVM.isRoleLoading) {
      _lastInitializedCafeteria = authVM.cafeteria;
      final menuVM = context.read<MenuViewModel>();
      
      // Use a small delay to ensure the UI has settled before starting heavy streams
      Future.delayed(const Duration(milliseconds: 500), () async {
        try {
          menuVM.initialize(authVM.cafeteria);
          await SeedService().seedIfEmpty();
          
          // Start the Watchman (Plan B)
          if (authVM.isAdmin) {
            WatchmanService().startWatchingAdminOrders(authVM.cafeteria);
          } else {
            WatchmanService().startWatchingUserOrders(authVM.user!.uid);
          }
        } catch (e) {
          debugPrint('Initialization error: $e');
        }
      });
    }

    // 4. Return appropriate view based on role
    Widget child = authVM.isAdmin ? const AdminMenuView() : const StudentMenuView();

    final connectivityVM = context.watch<ConnectivityViewModel>();

    return Stack(
      children: [
        child,
        if (connectivityVM.isOffline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(200),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Offline Mode - Orders will sync later',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
