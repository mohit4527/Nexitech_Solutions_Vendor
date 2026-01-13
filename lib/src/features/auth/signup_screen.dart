/// Sign Up Screen - Create new vendor profile
///
/// Handles vendor registration with personal information,
/// and profile setup for new vendors joining the FIXS platform
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_sizes.dart';
import '../../core/exceptions.dart';
import '../../core/utils.dart';
import '../../widgets/animated_button.dart';
import '../../core/widgets/fixs_logo.dart';

import 'auth_model.dart';
import 'auth_providers.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedGender; // Changed to nullable and no default value
  int? _selectedAge; // Changed to nullable and no default value
  String _selectedRole = 'Vendor'; // Fixed to Vendor only

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<int> _ageOptions = [
    20,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    38,
    39,
    40,
    41,
    42,
    43,
    44,
    45,
    46,
    47,
    48,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    57,
    58,
    59,
    60,
    61,
    62,
    63,
    64,
    65,
    66,
    67,
    68,
    69,
    70,
    71,
    72,
    73,
    74,
    75,
    76,
    77,
    78,
    79,
    80,
    81,
    82,
    83,
    84,
    85,
    86,
    87,
    88,
    89
  ];

  @override
  void initState() {
    super.initState();

    print('🚀 [SIGNUP_SCREEN] SignUp screen initialized - DIRECT SIGNUP MODE');
    print(
        '📝 [SIGNUP_SCREEN] User existence check disabled - will handle duplicates at API level');

    // Listen for auth state changes (only for error handling)
    ref.listenManual(authStateProvider, (previous, next) {
      print(
          '🔄 [SIGNUP_SCREEN] Auth state changed: ${previous?.status} -> ${next.status}');

      if (next.errorMessage != null) {
        print('❌ [SIGNUP_SCREEN] Auth error: ${next.errorMessage}');
        // Show error message
        AppUtils.showSnackBar(
          context,
          next.errorMessage!,
          backgroundColor: Theme.of(context).colorScheme.error,
          textColor: Colors.white,
        );
        ref.read(authStateProvider.notifier).clearError();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Red Header Section - Same as Login
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE53935), // FIXS logo red
                  Color(0xFFD32F2F), // Darker red
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Back Button
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const Spacer(),
                    ],
                  ),

                  // Logo and Title
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(60),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const FixsLogoLarge(size: 120),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Create Your Profile',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Join the FIXS vendor community',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Pure White Bottom Section with rounded top
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE53935).withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enter your details to create profile',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSignUpForm(context, authState),
                    const SizedBox(height: 24),
                    _buildLoginSection(context),
                    const SizedBox(height: 16),
                    _buildFooter(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm(BuildContext context, AuthState authState) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full Name
          Text(
            'Full Name',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Enter your full name',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Full name is required';
              if (value!.length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),

          const VerticalSpacing.medium(),

          // Mobile Number
          Text(
            'Mobile Number',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: const InputDecoration(
              hintText: 'Enter your mobile number',
              prefixIcon: Icon(Icons.phone),
              prefixText: '+91 ',
            ),
            validator: (value) =>
                ref.read(phoneValidationProvider(value ?? '')),
          ),

          const VerticalSpacing.medium(),

          // Email
          Text(
            'Email Address',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Enter your email address',
              prefixIcon: Icon(Icons.email),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Email is required';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                  .hasMatch(value!)) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),

          const VerticalSpacing.medium(),

          // Gender Dropdown
          Text(
            'Gender',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
              hintText: 'Select your gender',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select your gender';
              }
              return null;
            },
            items: _genderOptions
                .map((gender) => DropdownMenuItem(
                      value: gender,
                      child: Text(gender),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedGender = value;
                });
              }
            },
          ),

          const VerticalSpacing.medium(),

          // Age Dropdown
          Text(
            'Age',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          DropdownButtonFormField<int>(
            value: _selectedAge,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.cake),
              hintText: 'Select your age',
            ),
            validator: (value) {
              if (value == null) {
                return 'Please select your age';
              }
              return null;
            },
            items: _ageOptions
                .map((age) => DropdownMenuItem(
                      value: age,
                      child: Text('$age years'),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedAge = value;
                });
              }
            },
          ),

          const VerticalSpacing.medium(),

          // Role Field (Read-only, fixed to Vendor)
          Text(
            'Role',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const VerticalSpacing.small(),
          TextFormField(
            initialValue: 'Vendor',
            readOnly: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.work),
              hintText: 'Your role',
              filled: true,
              fillColor: Color(0xFFF5F5F5), // Light grey background
            ),
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),

          const VerticalSpacing.extraLarge(),

          // Submit Button
          AnimatedButton.primary(
            onPressed: _handleCreateProfile,
            isLoading: authState.isLoading,
            width: double.infinity,
            height: AppSizes.buttonLarge,
            child: Text(
              'Create Profile',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Already Have Account
        ],
      ),
    );
  }

  Widget _buildLoginSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Already have an account?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sign in to your existing account and continue your journey',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE53935), Color(0xFFFF5252)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53935).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => context.go('/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.login, size: 22, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Sign In',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Text(
          'By continuing, you agree to our',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () =>
                  AppUtils.launchURL('https://fixssalon.com/terms'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Terms of Service',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                      decoration: TextDecoration.underline,
                    ),
              ),
            ),
            Text(
              ' and ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextButton(
              onPressed: () =>
                  AppUtils.launchURL('https://fixssalon.com/privacy'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Privacy Policy',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                      decoration: TextDecoration.underline,
                    ),
              ),
            ),
          ],
        ),
        const VerticalSpacing.large(),
      ],
    );
  }

  void _handleCreateProfile() async {
    print('🔐 [SIGNUP_SCREEN] Create Profile button pressed');
    print('📋 [SIGNUP_SCREEN] Form validation...');

    if (_formKey.currentState?.validate() ?? false) {
      print('✅ [SIGNUP_SCREEN] Form validation passed');

      // Additional validation for dropdown fields
      if (_selectedGender == null) {
        print('❌ [SIGNUP_SCREEN] Gender not selected');
        AppUtils.showSnackBar(
          context,
          'Please select your gender',
          backgroundColor: Theme.of(context).colorScheme.error,
          textColor: Colors.white,
        );
        return;
      }

      if (_selectedAge == null) {
        print('❌ [SIGNUP_SCREEN] Age not selected');
        AppUtils.showSnackBar(
          context,
          'Please select your age',
          backgroundColor: Theme.of(context).colorScheme.error,
          textColor: Colors.white,
        );
        return;
      }

      FocusScope.of(context).unfocus();

      try {
        print('🚀 [SIGNUP_SCREEN] Starting signup process directly...');
        await _proceedWithSignup();
      } catch (error) {
        print('💥 [SIGNUP_SCREEN] Error during registration: $error');
        AppUtils.showSnackBar(
          context,
          'An error occurred. Please try again.',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      }
    } else {
      print('❌ [SIGNUP_SCREEN] Form validation failed');
    }
  }

  Future<void> _proceedWithSignup() async {
    try {
      // Step 2: Create vendor profile with all the collected data
      final profileData = {
        'name': _nameController.text,
        'mobile': _phoneController.text,
        'email': _emailController.text,
        'gender': _selectedGender!.toLowerCase(),
        'age': _selectedAge!,
        'role': _selectedRole.toLowerCase(),
      };

      print('📊 [SIGNUP_SCREEN] Profile data prepared: $profileData');
      print('🚀 [SIGNUP_SCREEN] Starting vendor registration...');
      print(
          '📝 [SIGNUP_SCREEN] Note: Any duplicate user errors will be handled by the API');

      // Call the signup API directly
      final authService = ref.read(authServiceProvider);
      final signupResult = await authService.vendorSignup(profileData);

      signupResult.when(
        success: (signupResponse) {
          // Signup successful
          print('✅ [SIGNUP_SCREEN] Registration successful');
          AppUtils.showSnackBar(
            context,
            'Profile created successfully! Now login with your number.',
            backgroundColor: Colors.green,
            textColor: Colors.white,
          );

          // Navigate to login screen with phone number
          context.go('/login?phone=${_phoneController.text}');
        },
        failure: (exception) {
          // Signup failed
          print('❌ [SIGNUP_SCREEN] Registration failed: $exception');

          // Check if it's a duplicate user error
          String errorMessage = exception.message.toLowerCase();
          if (errorMessage.contains('already') ||
              errorMessage.contains('exist') ||
              errorMessage.contains('duplicate') ||
              errorMessage.contains('registered')) {
            AppUtils.showSnackBar(
              context,
              'User already registered with this mobile number or email. Please login instead.',
              backgroundColor: Colors.orange,
              textColor: Colors.white,
            );
          } else {
            AppUtils.showSnackBar(
              context,
              'Registration failed. ${exception.message}',
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );
          }
        },
      );
    } catch (error) {
      print('💥 [SIGNUP_SCREEN] Error during registration: $error');
      AppUtils.showSnackBar(
        context,
        'An error occurred. Please try again.',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    }
  }
}
