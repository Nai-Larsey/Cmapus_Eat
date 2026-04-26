import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';

class AdminSignupView extends StatefulWidget {
  const AdminSignupView({super.key});

  @override
  State<AdminSignupView> createState() => _AdminSignupViewState();
}

class _AdminSignupViewState extends State<AdminSignupView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _staffCodeController = TextEditingController(); // For "Staff Only" validation
  final _formKey = GlobalKey<FormState>();
  String _selectedCafeteria = 'Oyibi';

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                children: [
                  const Icon(Icons.badge_rounded, size: 64, color: Colors.blueAccent),
                  const SizedBox(height: 24),
                  const Text(
                    'Staff Registration',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Join the Cafeteria Management Team',
                    style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  Card(
                    color: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nameController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _buildInput(label: 'Full Name', icon: Icons.person_outline),
                              validator: (val) => val == null || val.isEmpty ? 'Enter name' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _buildInput(label: 'Staff Email', icon: Icons.email_outlined),
                              validator: (val) => val == null || !val.contains('@') ? 'Invalid email' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              style: const TextStyle(color: Colors.white),
                              obscureText: true,
                              decoration: _buildInput(label: 'Password', icon: Icons.lock_outline),
                              validator: (val) => val == null || val.length < 6 ? '6+ chars required' : null,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCafeteria,
                              dropdownColor: const Color(0xFF1E293B),
                              style: const TextStyle(color: Colors.white),
                              decoration: _buildInput(label: 'Assigned Campus', icon: Icons.location_on_outlined),
                              items: ['Oyibi', 'Techiman', 'Kumasi']
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (val) => setState(() => _selectedCafeteria = val!),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _staffCodeController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _buildInput(label: 'Admin Staff Code', icon: Icons.security_rounded),
                              validator: (val) => val != 'VVU-ADMIN' ? 'Invalid staff authorization code' : null,
                            ),
                            if (authVM.errorMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Text(authVM.errorMessage!, style: const TextStyle(color: Colors.redAccent)),
                              ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: authVM.isLoading ? null : () async {
                                  if (_formKey.currentState!.validate()) {
                                    final navigator = Navigator.of(context);
                                    final success = await authVM.signUp(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text.trim(),
                                      name: _nameController.text.trim(),
                                      cafeteria: _selectedCafeteria,
                                      isAdmin: true, // Key flag
                                    );
                                    if (success) {
                                      navigator.pop(); // Go back to login
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: authVM.isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const Text('REGISTER AS ADMIN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to Admin Login', style: TextStyle(color: Colors.blueGrey)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInput({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.blueGrey),
      prefixIcon: Icon(icon, color: Colors.blueGrey),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.5))),
      filled: true,
      fillColor: Colors.black.withValues(alpha: 0.1),
    );
  }
}
