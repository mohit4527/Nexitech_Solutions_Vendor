/// Login Screen - Phone number input and OTP verification
///
/// Handles the complete authentication flow including phone number entry,
/// OTP request, verification, and navigation to dashboard upon success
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
import '../../debug/token_debug.dart';
import '../shops/shop_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? phone;

  const LoginScreen({super.key, this.phone});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _pageFocusNode = FocusNode();

  bool _isOtpStage = false;
  bool _navigationInProgress = false; // Flag to prevent multiple navigations
  bool _isManualLogin = false; // Track if user manually logged in

  @override
  void initState() {
    super.initState();
    print('🚀 [LOGIN_SCREEN] LoginScreen initState() called');
    _navigationInProgress = false; // Reset navigation flag
    _isManualLogin = false; // Reset manual login flag
    print('🔄 [LOGIN_SCREEN] Manual login flag reset to false');

    // Pre-fill phone number if coming from signup
    if (widget.phone != null && widget.phone!.isNotEmpty) {
      _phoneController.text = widget.phone!;
      print('📱 [LOGIN_SCREEN] Pre-filled phone number: ${widget.phone}');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _pageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otpState = ref.watch(otpStateProvider);
    final authState = ref.watch(authStateProvider);

    print(
        '🔄 [LOGIN_SCREEN] Build method called - Auth Status: ${authState.status}');
    print('🔄 [LOGIN_SCREEN] Current user: ${authState.user?.name ?? 'null'}');
    print('🔄 [LOGIN_SCREEN] Is OTP Stage: $_isOtpStage');

    // Listen for auth state changes with proper ref context
    ref.listen(authStateProvider, (previous, next) {
      print('👀 [LOGIN_SCREEN] Auth state listener triggered:');
      print('   Previous status: ${previous?.status ?? 'null'}');
      print('   Current status: ${next.status}');
      print('   Is authenticated: ${next.status == AuthStatus.authenticated}');
      print('   Current user: ${next.user?.name ?? 'null'}');
      print('   Manual login flag: $_isManualLogin');

      // Only navigate if this is a manual login (OTP verification)
      if (next.status == AuthStatus.authenticated &&
          next.user != null &&
          !_navigationInProgress &&
          _isManualLogin) {
        _navigationInProgress = true; // Prevent multiple navigations
        print(
            '✅ [LOGIN_SCREEN] Manual auth detected - User authenticated, navigating to shop setup...');
        print(
            '🚀 [LOGIN_SCREEN] Current route: ${GoRouter.of(context).routerDelegate.currentConfiguration.uri.path}');

        // Fetch shops to determine navigation destination
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) {
            print(
                '🏪 [LOGIN_SCREEN] Fetching shops to determine navigation...');

            ref.read(shopsProvider.notifier).fetchShops().then((_) {
              if (!mounted || !context.mounted) {
                _navigationInProgress = false;
                return;
              }

              final shopsState = ref.read(shopsProvider);
              try {
                // Always navigate to dashboard after login
                // User can setup shop from profile if needed
                print(
                    '🏪 [LOGIN_SCREEN] User login successful, navigating to dashboard (shops: ${shopsState.shops.length})');
                context.go('/dashboard');
                print('✅ [LOGIN_SCREEN] Navigation completed');
              } catch (e) {
                print('❌ [LOGIN_SCREEN] Navigation error: $e');
              } finally {
                _navigationInProgress = false;
              }
            }).catchError((Object error) {
              print('❌ [LOGIN_SCREEN] Error fetching shops: $error');
              // Fallback to dashboard on error
              if (mounted && context.mounted) {
                try {
                  context.go('/dashboard');
                  print(
                      '✅ [LOGIN_SCREEN] Fallback navigation to dashboard completed');
                } catch (e) {
                  print('❌ [LOGIN_SCREEN] Fallback navigation error: $e');
                }
              }
              _navigationInProgress = false;
            });
          } else {
            print('⚠️ [LOGIN_SCREEN] Widget not mounted, skipping navigation');
            _navigationInProgress = false;
          }
        });
      } else {
        print(
            '🚫 [LOGIN_SCREEN] Navigation skipped - Manual login flag: $_isManualLogin, Nav in progress: $_navigationInProgress');
      }
    });

    // Listen for OTP state changes
    ref.listen(otpStateProvider, (previous, next) {
      if (next.errorMessage != null) {
        AppUtils.showSnackBar(
          context,
          next.errorMessage!,
          backgroundColor: Theme.of(context).colorScheme.error,
          textColor: Colors.white,
        );
        ref.read(otpStateProvider.notifier).clearError();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Green Header Section
          Container(
            height: MediaQuery.of(context).size.height * 0.5,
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
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // FIXS Logo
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
                      'Welcome to FIXS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your Premier Salon Booking Experience',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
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
                      'Login with Mobile',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enter your mobile number to continue',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildLoginForm(context, otpState, authState),
                    if (_isOtpStage) ...[
                      const SizedBox(height: 16),
                      _buildResendSection(context, otpState),
                    ],
                    const SizedBox(height: 24),
                    _buildSignUpSection(context),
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

  Widget _buildLoginForm(
      BuildContext context, OtpState otpState, AuthState authState) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_isOtpStage) ...[
            // Phone Number Input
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
              decoration: InputDecoration(
                hintText: 'Enter your mobile number',
                prefixIcon: const Icon(Icons.phone),
                prefixText: '+91 ',
                prefixStyle: Theme.of(context).textTheme.bodyLarge,
              ),
              validator: (value) =>
                  ref.read(phoneValidationProvider(value ?? '')),
              onFieldSubmitted: (_) => _handleSendOtp(),
            ),
          ] else ...[
            // OTP Input with 4 separate fields
            Text(
              'Enter OTP',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const VerticalSpacing.small(),

            // 4 Separate OTP Fields
            OtpInputField(
              length: 4,
              onChanged: (otp) {
                _otpController.text = otp;
              },
              onCompleted: (otp) {
                _otpController.text = otp;
                // Auto-verify when all 4 digits entered
                if (otp.length == 4) {
                  _handleVerifyOtp();
                }
              },
            ),
            const SizedBox(height: 8),
            if (_otpController.text.isNotEmpty &&
                _otpController.text.length != 4)
              Text(
                'Please enter all 4 digits',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: AnimatedButton(
              onPressed: _isOtpStage ? _handleVerifyOtp : _handleSendOtp,
              child: Text(
                _isOtpStage ? 'Verify OTP' : 'Send OTP',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              isLoading: authState.isLoading || otpState.isLoading,
            ),
          ),
          if (_isOtpStage) ...[
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _isOtpStage = false;
                    _otpController.clear();
                  });
                  ref.read(otpStateProvider.notifier).clearState();
                },
                child: const Text(
                  'Change Phone Number',
                  style: TextStyle(
                    color: Color(0xFFE53935),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResendSection(BuildContext context, OtpState otpState) {
    return Center(
      child: Column(
        children: [
          if (otpState.canResend)
            TextButton(
              onPressed: _handleResendOtp,
              child: const Text(
                'Resend OTP',
                style: TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            Text(
              'Resend OTP in ${otpState.resendAfter ?? 0}s',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          const SizedBox(height: 8),
          Text(
            'Didn\'t receive OTP? Check your phone or try again.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE53935).withOpacity(0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'New to FIXS?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Join our platform and start managing your salon business',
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
              onPressed: () {
                print('Create Profile button tapped!'); // Debug log
                try {
                  // Clear any error states first
                  ref.read(authStateProvider.notifier).clearError();
                  ref.read(otpStateProvider.notifier).clearState();

                  // Navigate to signup
                  context.go('/signup');
                } catch (e) {
                  print('Navigation error: $e');
                  // Fallback navigation
                  Navigator.pushNamed(context, '/signup');
                }
              },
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
                  Icon(Icons.person_add, size: 22, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Create Profile',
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
        const VerticalSpacing.large(),
      ],
    );
  }

  void _handleSendOtp() async {
    if (_formKey.currentState?.validate() ?? false) {
      print(
          '📱 [LOGIN_SCREEN] Validating vendor registration for: ${_phoneController.text}');
      FocusScope.of(context).unfocus();

      // Frontend validation: Check for obviously fake numbers
      final phoneNumber = _phoneController.text;
      if (_isSuspiciousNumber(phoneNumber)) {
        print('⚠️ [LOGIN_SCREEN] Suspicious number detected: $phoneNumber');
        AppUtils.showSnackBar(
          context,
          '⚠️ This number looks suspicious. Please use a valid registered number or signup first.',
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
        return;
      }

      try {
        // Use the proper auth service to send OTP
        final authService = ref.read(authServiceProvider);
        final otpResult =
            await authService.vendorSendOtp(_phoneController.text);

        otpResult.when(
          success: (otpResponse) {
            print('✅ [LOGIN_SCREEN] OTP sent successfully');

            // Switch to OTP stage
            setState(() {
              _isOtpStage = true;
            });

            AppUtils.showSnackBar(
              context,
              'OTP sent successfully to +91 ${_phoneController.text}',
              backgroundColor: Theme.of(context).colorScheme.primary,
              textColor: Colors.white,
            );
          },
          failure: (exception) {
            // Handle API errors properly
            print('❌ [LOGIN_SCREEN] OTP sending failed: $exception');

            String errorMessage = exception.message;
            if (errorMessage.toLowerCase().contains('not found') ||
                errorMessage.toLowerCase().contains('not registered') ||
                errorMessage.toLowerCase().contains('does not exist')) {
              AppUtils.showSnackBar(
                context,
                'Register first! Number is not registered.',
                backgroundColor: Colors.orange,
                textColor: Colors.white,
              );
            } else {
              AppUtils.showSnackBar(
                context,
                'Failed to send OTP. Please try again.',
                backgroundColor: Colors.green,
                textColor: Colors.white,
              );
            }
          },
        );
      } catch (error) {
        print('❌ [LOGIN_SCREEN] Error during OTP sending: $error');

        String errorMessage = error.toString().toLowerCase();
        if (errorMessage.contains('not found') ||
            errorMessage.contains('not registered') ||
            errorMessage.contains('invalid') ||
            errorMessage.contains('does not exist')) {
          AppUtils.showSnackBar(
            context,
            'Phone number not registered. Please signup first.',
            backgroundColor: Colors.green,
            textColor: Colors.white,
          );
        } else {
          AppUtils.showSnackBar(
            context,
            'Failed to send OTP. Please try again.',
            backgroundColor: Colors.green,
            textColor: Colors.white,
          );
        }
      }
    }
  }

  /// Check if number looks suspicious (repeated digits, sequential, etc.)
  bool _isSuspiciousNumber(String phone) {
    // Check for all same digits (0000000000, 1111111111, etc.)
    if (RegExp(r'^(\d)\1{9}$').hasMatch(phone)) {
      print('🚫 [VALIDATION] All same digits detected');
      return true;
    }

    // Check for sequential ascending (0123456789, 1234567890, etc.)
    bool isSequential = true;
    for (int i = 1; i < phone.length; i++) {
      int current = int.parse(phone[i]);
      int previous = int.parse(phone[i - 1]);
      if (current != (previous + 1) % 10) {
        isSequential = false;
        break;
      }
    }
    if (isSequential) {
      print('🚫 [VALIDATION] Sequential digits detected');
      return true;
    }

    // Check for sequential descending (9876543210, etc.)
    isSequential = true;
    for (int i = 1; i < phone.length; i++) {
      int current = int.parse(phone[i]);
      int previous = int.parse(phone[i - 1]);
      if (current != (previous - 1 + 10) % 10) {
        isSequential = false;
        break;
      }
    }
    if (isSequential) {
      print('🚫 [VALIDATION] Sequential descending digits detected');
      return true;
    }

    // Numbers that start with 00, 11, 22, etc. and are clearly fake
    if (phone.startsWith('00') ||
        phone.startsWith('11') ||
        phone.startsWith('99') && phone.endsWith('99')) {
      print('🚫 [VALIDATION] Suspicious pattern detected');
      return true;
    }

    return false;
  }

  void _handleVerifyOtp() async {
    if (_formKey.currentState?.validate() ?? false) {
      print(
          '🔐 [LOGIN_SCREEN] Verifying vendor login for: ${_phoneController.text}');
      FocusScope.of(context).unfocus();

      try {
        // Use vendor-specific login API
        final authService = ref.read(authServiceProvider);
        final loginResult = await authService.vendorLogin(
            _phoneController.text, _otpController.text);

        loginResult.when(
          success: (loginResponse) {
            if (loginResponse.success) {
              print('🎉 [LOGIN_SCREEN] User authenticated successfully');
              print(
                  '📦 [LOGIN_SCREEN] Login response user: ${loginResponse.user?.name}');
              String tokenPreview = loginResponse.accessToken ?? '';
              if (tokenPreview.isNotEmpty && tokenPreview.length > 20) {
                tokenPreview = '${tokenPreview.substring(0, 20)}...';
              } else {
                tokenPreview = tokenPreview.isEmpty ? 'No token' : tokenPreview;
              }
              print('📦 [LOGIN_SCREEN] Login response token: $tokenPreview');

              // Mark this as manual login (OTP verification)
              _isManualLogin = true;
              print('🔑 [LOGIN_SCREEN] Manual login flag set to true');

              // Update auth state through provider
              if (loginResponse.user != null) {
                final authState = AuthState(
                  user: loginResponse.user!,
                  accessToken: loginResponse.accessToken ?? '',
                  refreshToken: loginResponse.refreshToken ?? '',
                  status: AuthStatus.authenticated,
                  isLoading: false,
                );

                print(
                    '🔄 [LOGIN_SCREEN] Setting auth state with user: ${authState.user?.name ?? 'Unknown'}');
                print(
                    '🔄 [LOGIN_SCREEN] Auth status being set to: ${authState.status}');

                // Set the auth state manually
                ref.read(authStateProvider.notifier).setAuthState(authState);

                print('✅ [LOGIN_SCREEN] Auth state set successfully');

                // Debug: Check tokens after setting auth state
                print(
                    '🔍 [LOGIN_SCREEN] Debug - Checking tokens after auth state set...');
                TokenDebugger.checkTokensInStorage();

                // Force a manual check of the auth state after setting
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) {
                    print(
                        '⚠️ [LOGIN_SCREEN] Widget disposed, skipping verification');
                    return;
                  }

                  final currentAuthState = ref.read(authStateProvider);
                  print(
                      '🔍 [LOGIN_SCREEN] Auth state verification after setting:');
                  print('   Status: ${currentAuthState.status}');
                  print('   User: ${currentAuthState.user?.name ?? 'null'}');
                  print(
                      '   Is authenticated: ${currentAuthState.status == AuthStatus.authenticated}');

                  // For login after registration, go to dashboard
                  if (currentAuthState.status == AuthStatus.authenticated) {
                    print(
                        '🎯 [LOGIN_SCREEN] New user login successful, navigating to dashboard');
                    context.go('/dashboard');
                  }
                });
              } else {
                print('❌ [LOGIN_SCREEN] Login response user is null!');
              }

              AppUtils.showSnackBar(
                context,
                'Login successful!',
                backgroundColor: Colors.green,
                textColor: Colors.white,
              );

              print(
                  '✅ [LOGIN_SCREEN] Authentication successful! Auth state listener should trigger navigation...');

              // Backup navigation after delay
              Future.delayed(const Duration(milliseconds: 1000), () {
                if (!mounted) {
                  print(
                      '⚠️ [LOGIN_SCREEN] Widget disposed, skipping backup navigation');
                  return;
                }

                final finalAuthState = ref.read(authStateProvider);
                if (finalAuthState.status == AuthStatus.authenticated) {
                  print(
                      '🔄 [LOGIN_SCREEN] Backup navigation: going to dashboard');
                  try {
                    // Go to dashboard for all users
                    context.go('/dashboard');
                    print('✅ [LOGIN_SCREEN] Router redirect triggered');
                  } catch (e) {
                    print('❌ [LOGIN_SCREEN] Router redirect failed: $e');
                  }
                }
              });
            } else {
              // Login failed
              print('❌ [LOGIN_SCREEN] Login failed: ${loginResponse.message}');

              AppUtils.showSnackBar(
                context,
                loginResponse.message,
                backgroundColor: Colors.green,
                textColor: Colors.white,
              );
            }
          },
          failure: (exception) {
            print('❌ [LOGIN_SCREEN] Login error: $exception');

            // Check for specific error types
            String errorMessage = exception.message.toLowerCase();
            if (errorMessage.contains('otp not found') ||
                errorMessage.contains('otp expired') ||
                errorMessage.contains('invalid otp')) {
              AppUtils.showSnackBar(
                context,
                'OTP has expired. Please request a new OTP.',
                backgroundColor: Colors.orange,
                textColor: Colors.white,
              );

              // Reset to phone input stage
              setState(() {
                _isOtpStage = false;
                _otpController.clear();
              });
            } else {
              AppUtils.showSnackBar(
                context,
                'Login failed. Please check your OTP and try again.',
                backgroundColor: Colors.green,
                textColor: Colors.white,
              );
            }
          },
        );
      } catch (error) {
        print('❌ [LOGIN_SCREEN] Login error: $error');
        AppUtils.showSnackBar(
          context,
          'Login failed. Please check your OTP and try again.',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      }
    }
  }

  void _handleResendOtp() {
    print('🔄 [LOGIN_SCREEN] Resend OTP button pressed');
    ref.read(otpStateProvider.notifier).resendOtp();
  }
}

/// OTP Input Field Widget with enhanced UX
class OtpInputField extends StatefulWidget {
  final void Function(String) onChanged;
  final void Function(String) onCompleted;
  final int length;

  const OtpInputField({
    super.key,
    required this.onChanged,
    required this.onCompleted,
    this.length = 4,
  });

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.length, (index) => TextEditingController());
    _focusNodes = List.generate(widget.length, (index) => FocusNode());
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    widget.onChanged(_controllers.map((c) => c.text).join());

    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    // Check if all fields are filled
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == widget.length) {
      widget.onCompleted(otp);
    }
  }

  void _onBackspace(int index) {
    if (index > 0 && _controllers[index].text.isEmpty) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.length,
        (index) => Container(
          width: 60,
          height: 60,
          margin: EdgeInsets.only(
            left: index == 0 ? 0 : 8,
            right: index == widget.length - 1 ? 0 : 8,
          ),
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.all(0),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.grey[300]!,
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE53935),
                  width: 2.5,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (value) => _onChanged(value, index),
            onTap: () {
              _controllers[index].selection = TextSelection.fromPosition(
                TextPosition(offset: _controllers[index].text.length),
              );
            },
            onFieldSubmitted: (value) {
              if (value.isEmpty) {
                _onBackspace(index);
              }
            },
          ),
        ),
      ),
    );
  }
}
