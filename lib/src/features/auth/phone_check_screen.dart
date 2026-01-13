/// Phone Number Check Screen - Verify if user is registered
///
/// First step in auth flow. Checks if phone number is registered.
/// If registered: proceed to login/OTP
/// If not registered: show snackbar, redirect to signup
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/exceptions.dart';
import '../../core/utils.dart';
import '../../widgets/animated_button.dart';
import '../../core/widgets/fixs_logo.dart';

import 'auth_providers.dart';

class PhoneCheckScreen extends ConsumerStatefulWidget {
  const PhoneCheckScreen({super.key});

  @override
  ConsumerState<PhoneCheckScreen> createState() => _PhoneCheckScreenState();
}

class _PhoneCheckScreenState extends ConsumerState<PhoneCheckScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    print('📱 [PHONE_CHECK] PhoneCheckScreen initialized');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _checkPhoneNumber() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final phone = _phoneController.text.trim();
      print('📱 [PHONE_CHECK] Checking if phone exists: $phone');

      // Call API to check if user exists
      final authService = ref.read(authServiceProvider);
      final result = await authService.checkUserExists(phone, '');

      result.when(
        success: (userExistsData) {
          print('✅ [PHONE_CHECK] API Response: $userExistsData');

          final userExists = (userExistsData['userExists'] as bool?) ?? false;
          final emailExists = (userExistsData['emailExists'] as bool?) ?? false;

          print(
              '📱 [PHONE_CHECK] User exists: $userExists, Email exists: $emailExists');

          if (userExists) {
            // User is registered, proceed to login/OTP
            print('✅ [PHONE_CHECK] User found, navigating to login with phone');
            if (mounted) {
              context.go('/login?phone=$phone');
            }
          } else {
            // User not registered, show snackbar and stay on screen
            print('❌ [PHONE_CHECK] User not registered, showing snackbar');
            if (mounted) {
              setState(() {
                _errorMessage =
                    'Phone number not registered. Please sign up first.';
              });

              AppUtils.showSnackBar(
                context,
                'Register first - OTP will be sent during signup',
                backgroundColor: Colors.orange,
                textColor: Colors.white,
                duration: const Duration(seconds: 3),
              );

              // Optional: Auto-navigate to signup after delay
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted) {
                  context.go('/signup');
                }
              });
            }
          }
        },
        failure: (exception) {
          print('❌ [PHONE_CHECK] Error checking phone: ${exception.message}');

          if (mounted) {
            setState(() {
              _errorMessage = exception.message;
            });

            AppUtils.showSnackBar(
              context,
              'Error checking phone number. Please try again.',
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );
          }
        },
      );
    } catch (e) {
      print('💥 [PHONE_CHECK] Unexpected error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'An unexpected error occurred';
        });

        AppUtils.showSnackBar(
          context,
          'An error occurred. Please try again.',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Logo
              const FixsLogo(size: 80),

              const SizedBox(height: 32),

              // Title
              Text(
                'Welcome Back!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Enter your phone number to check if you\'re registered',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF666666),
                      fontWeight: FontWeight.w400,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Phone number input
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: InputDecoration(
                        prefixText: '+91 ',
                        prefixStyle: const TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontWeight: FontWeight.w500,
                        ),
                        hintText: '9999999999',
                        hintStyle: const TextStyle(
                          color: Color(0xFFCCCCCC),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Phone number is required';
                        }
                        if (value.length < 10) {
                          return 'Please enter a valid 10-digit phone number';
                        }
                        return null;
                      },
                      enabled: !_isLoading,
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.green.shade700, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Check Button
              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  onPressed: _isLoading ? null : _checkPhoneNumber,
                  isLoading: _isLoading,
                  child: const Text('Check Phone Number'),
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Signup Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "New user? ",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF666666),
                        ),
                  ),
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () {
                            print('📱 [PHONE_CHECK] Navigating to signup');
                            context.go('/signup');
                          },
                    child: Text(
                      'Sign up here',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFE53935),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
