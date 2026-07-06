import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../dashboard/presentation/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole      = 'Admin';
  bool _obscurePassword     = true;
  bool _isLoading           = false;

  final _roles = ['Admin', 'Student', 'Staff'];

  void _login() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter email and password')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (_) => const DashboardScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = 'Login failed';
      if (e.code == 'user-not-found')
        message = 'No user found with this email';
      if (e.code == 'wrong-password')
        message = 'Incorrect password';
      if (e.code == 'invalid-credential')
        message = 'Invalid email or password';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade800,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark
        ? const Color(0xFF0D0D0D)
        : const Color(0xFFF5F5F5);
    final cardColor = isDark
        ? const Color(0xFF1A1A1A)
        : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2E2E2E)
        : const Color(0xFFE0E0E0);
    final textColor =
        isDark ? Colors.white : Colors.black;
    final subTextColor =
        isDark ? Colors.grey : Colors.grey.shade600;
    final fillColor = isDark
        ? const Color(0xFF252525)
        : const Color(0xFFEEEEEE);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: 24),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),

              // Logo
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cardColor,
                    border: Border.all(
                        color: AppColors.secondary,
                        width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary
                            .withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.bolt,
                      size: 38,
                      color: AppColors.secondary),
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: Text('Welcome Back',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  )),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text('Sign in to WattWarriors',
                  style: TextStyle(
                      fontSize: 14,
                      color: subTextColor)),
              ),
              const SizedBox(height: 40),

              // Role selector
              Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius:
                      BorderRadius.circular(12),
                  border:
                      Border.all(color: borderColor),
                ),
                child: Row(
                  children: _roles.map((role) {
                    final selected =
                        _selectedRole == role;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _selectedRole = role),
                        child: AnimatedContainer(
                          duration: const Duration(
                              milliseconds: 200),
                          margin:
                              const EdgeInsets.all(4),
                          padding:
                              const EdgeInsets.symmetric(
                                  vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                          child: Text(role,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  FontWeight.w600,
                              color: selected
                                  ? Colors.black
                                  : subTextColor,
                            )),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Email
              TextField(
                controller: _emailController,
                keyboardType:
                    TextInputType.emailAddress,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Email',
                  filled: true,
                  fillColor: fillColor,
                  hintStyle: TextStyle(
                      color: subTextColor),
                  prefixIcon: Icon(
                      Icons.email_outlined,
                      color: subTextColor,
                      size: 20),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Password',
                  filled: true,
                  fillColor: fillColor,
                  hintStyle: TextStyle(
                      color: subTextColor),
                  prefixIcon: Icon(
                      Icons.lock_outline,
                      color: subTextColor,
                      size: 20),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() =>
                        _obscurePassword =
                            !_obscurePassword),
                    child: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons
                              .visibility_off_outlined,
                      color: subTextColor,
                      size: 20,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Login button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      _isLoading ? null : _login,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ))
                      : Text(
                          'Login as $_selectedRole'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}