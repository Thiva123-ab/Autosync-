import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import '../../../core/routing/route_names.dart';

class StaffLoginPage extends StatefulWidget {
  final String title;
  const StaffLoginPage({Key? key, required this.title}) : super(key: key);

  @override
  State<StaffLoginPage> createState() => _StaffLoginPageState();
}

class _StaffLoginPageState extends State<StaffLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
        throw Exception('Please enter your email and password.');
      }
      
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        
        // Auto-fix roles for test accounts if they were created manually or missing a role
        String? roleToSet;
        if (email.startsWith('admin@')) roleToSet = 'admin';
        if (email.startsWith('mechanic@')) roleToSet = 'mechanic';
        if (email.startsWith('advisor@') || email.startsWith('service_advisor@')) roleToSet = 'service_advisor';

        final userDoc = await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).get();
        final updateData = <String, dynamic>{'email': email};
        if (roleToSet != null) {
          updateData['role'] = roleToSet;
        }
        final existingName = (userDoc.data()?['name'] ?? '').toString().trim();
        if (existingName.isEmpty) {
          updateData['name'] = email.split('@').first;
        }

        // Ensure email, name, and role are set in Firestore
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set(
          updateData, 
          SetOptions(merge: true)
        );
      } on FirebaseAuthException catch (e) {
        // If the account doesn't exist and it's a test account, create it automatically!
        if ((e.code == 'user-not-found' || e.code == 'invalid-credential') && 
            (email.startsWith('admin@') || email.startsWith('mechanic@') || email.startsWith('advisor@'))) {
          
          setState(() { _errorMessage = 'First time login: Auto-creating test account...'; });
          
          try {
            final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: email,
              password: password,
            );
            
            String role = 'admin';
            if (email.startsWith('mechanic')) role = 'mechanic';
            if (email.startsWith('advisor')) role = 'service_advisor';
            
            await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
              'role': role,
              'email': email,
              'name': email.split('@').first,
            });
            // After creating, they are logged in automatically.
          } on FirebaseAuthException catch (createError) {
            if (createError.code == 'email-already-in-use') {
              throw Exception('Incorrect password. The account already exists.');
            }
            rethrow;
          }
        } else {
          rethrow;
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message ?? 'An error occurred during login.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _generateTestAccounts() async {
    setState(() { _isLoading = true; _errorMessage = 'Creating test accounts...'; });
    final accounts = [
      {'email': 'admin@autosync.com', 'role': 'admin', 'name': 'admin'},
      {'email': 'mechanic@autosync.com', 'role': 'mechanic', 'name': 'mechanic'},
      {'email': 'advisor@autosync.com', 'role': 'service_advisor', 'name': 'advisor'},
    ];
    try {
      for (var acc in accounts) {
        try {
          final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: acc['email']!,
            password: 'Password123!',
          );
          await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set(acc);
        } catch (e) {
          // Ignore if already exists
        }
      }
      await FirebaseAuth.instance.signOut(); // Sign out from the newly created accounts
      setState(() { _errorMessage = 'Test accounts created! Emails: admin@..., mechanic@..., advisor@autosync.com. Password: Password123!'; });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F1A),
          image: DecorationImage(
            image: const NetworkImage('https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?q=80&w=2574&auto=format&fit=crop'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.4),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.2),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 30, offset: const Offset(0, 15)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFF4081).withOpacity(0.1),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFF4081).withOpacity(0.2), blurRadius: 30)
                              ],
                            ),
                            child: const Icon(Icons.admin_panel_settings_outlined, size: 60, color: Color(0xFFFF4081)),
                          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                          const SizedBox(height: 24),
                          GestureDetector(
                            onLongPress: _generateTestAccounts,
                            child: const Text(
                              'Staff Portal',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ).animate().fade(delay: 200.ms).slideY(begin: 0.2),
                          const SizedBox(height: 8),
                          Text(
                            'Authorized Personnel Only',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                          ).animate().fade(delay: 300.ms),
                          const SizedBox(height: 40),
                          if (_errorMessage != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ).animate().fade().scale(curve: Curves.easeOutBack),
                          
                          // Email Field
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ).animate().fade(delay: 400.ms).slideX(begin: -0.1),
                          const SizedBox(height: 16),
                          
                          // Password Field
                          _buildTextField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock_outline,
                            obscureText: true,
                          ).animate().fade(delay: 500.ms).slideX(begin: -0.1),
                          const SizedBox(height: 32),
                          
                          // Login Button
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF4081).withOpacity(0.4),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: const Color(0xFFFF4081),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('LOGIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ),
                          ).animate().fade(delay: 600.ms).slideY(begin: 0.2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icon, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF4081)), // Staff accent color
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
