/// Authentication providers using Riverpod
///
/// Contains state management for authentication flow including
/// OTP sending, verification, login state, and user session management
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/exceptions.dart';
import 'auth_model.dart';
import 'auth_repository.dart';

// Re-export authServiceProvider for easy access
export 'auth_repository.dart' show authServiceProvider;

/// Auth state provider - manages current authentication state
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepository);
});

/// Current user provider - derived from auth state
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.user;
});

/// Authentication status provider
final authStatusProvider = Provider<AuthStatus>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.status;
});

/// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authStatus = ref.watch(authStatusProvider);
  return authStatus == AuthStatus.authenticated;
});

/// Is loading provider
final isAuthLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.isLoading;
});

/// OTP state provider - manages OTP sending and verification
final otpStateProvider = StateNotifierProvider<OtpNotifier, OtpState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return OtpNotifier(authRepository);
});

/// Auth state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository)
      : super(const AuthState(status: AuthStatus.unauthenticated)) {
    _initializeAuth();
  }

  /// Initialize authentication state on app start
  Future<void> _initializeAuth() async {
    state = const AuthState(
      status: AuthStatus.loading,
      isLoading: true,
    );

    try {
      final initialState = await _authRepository.getInitialAuthState();

      if (initialState.status == AuthStatus.loading &&
          initialState.accessToken != null) {
        // Try to get fresh profile data
        final profileResult = await _authRepository.getProfile();

        profileResult.when(
          success: (user) {
            state = initialState.copyWith(
              user: user,
              status: AuthStatus.authenticated,
              isLoading: false,
            );
          },
          failure: (exception) {
            // Token might be expired, try to refresh
            _refreshToken();
          },
        );
      } else {
        state = initialState;
      }
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: 'Failed to initialize auth: ${e.toString()}',
        isLoading: false,
      );
    }
  }

  /// Verify OTP and login
  Future<void> verifyOtpAndLogin(String phoneNumber, String otp) async {
    state = const AuthState(
      status: AuthStatus.loading,
      isLoading: true,
    );

    final result = await _authRepository.verifyOtp(phoneNumber, otp);

    result.when(
      success: (authState) {
        state = authState;
      },
      failure: (exception) {
        state = AuthState(
          status: AuthStatus.error,
          errorMessage: exception.message,
          isLoading: false,
        );
      },
    );
  }

  /// Refresh authentication token
  Future<void> refreshToken() async {
    final result = await _authRepository.refreshToken();

    result.when(
      success: (authState) {
        state = authState;
      },
      failure: (exception) {
        // Refresh failed, logout user
        logout();
      },
    );
  }

  /// Internal refresh token method
  Future<void> _refreshToken() async {
    await refreshToken();
  }

  /// Update user profile
  Future<void> updateProfile(ProfileUpdateRequest request) async {
    if (state.user == null) return;

    state = state.copyWith(isLoading: true);

    final result = await _authRepository.updateProfile(request);

    result.when(
      success: (updatedUser) {
        state = state.copyWith(
          user: updatedUser,
          isLoading: false,
        );
      },
      failure: (exception) {
        state = state.copyWith(
          errorMessage: exception.message,
          isLoading: false,
        );
      },
    );
  }

  /// Logout user
  Future<void> logout() async {
    state = const AuthState(
      status: AuthStatus.loading,
      isLoading: true,
    );

    final result = await _authRepository.logout();

    result.when(
      success: (_) {
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          isLoading: false,
        );
      },
      failure: (exception) {
        // Even if logout API fails, clear local state
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          isLoading: false,
        );
      },
    );
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
    );

    final result = await _authRepository.deleteAccount();

    return result.when(
      success: (_) {
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          isLoading: false,
        );
        return true;
      },
      failure: (exception) {
        state = state.copyWith(
          errorMessage: exception.message,
          isLoading: false,
        );
        return false;
      },
    );
  }

  /// Clear error message
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }

  /// Check authentication status (for splash screen auto-login)
  Future<void> checkAuthStatus() async {
    await _initializeAuth();
  }

  /// Set auth state manually (for custom login flows)
  void setAuthState(AuthState newState) {
    state = newState;
    // Save to persistent storage
    _authRepository.saveAuthState(newState);
  }

  /// Get fresh profile data
  Future<void> refreshProfile() async {
    if (!isAuthenticated) return;

    final result = await _authRepository.getProfile();

    result.when(
      success: (user) {
        state = state.copyWith(user: user);
      },
      failure: (exception) {
        // Handle profile refresh failure
        if (exception is UnauthorizedException) {
          logout();
        }
      },
    );
  }

  /// Check if user is authenticated
  bool get isAuthenticated => state.status == AuthStatus.authenticated;

  /// Check if user profile is complete
  bool get isProfileComplete {
    final user = state.user;
    if (user == null) return false;

    return user.name.isNotEmpty &&
        user.email.isNotEmpty &&
        user.businessName != null &&
        user.businessAddress != null &&
        user.city != null &&
        user.state != null;
  }

  /// Check if KYC is completed
  bool get isKycCompleted => state.user?.kycCompleted ?? false;

  /// Create vendor account
  Future<void> createVendorAccount(Map<String, dynamic> vendorData) async {
    state = const AuthState(
      status: AuthStatus.loading,
      isLoading: true,
    );

    final result = await _authRepository.createVendorAccount(vendorData);

    result.when(
      success: (authState) {
        state = authState;
      },
      failure: (exception) {
        state = AuthState(
          status: AuthStatus.error,
          errorMessage: exception.message,
          isLoading: false,
        );
      },
    );
  }

  /// Sign up with profile data (OTP verification + profile creation)
  Future<void> signUpWithProfile(
    String phoneNumber,
    String otp,
    Map<String, dynamic> profileData,
  ) async {
    print('🎯 [AUTH_PROVIDER] Starting signUpWithProfile...');
    print('📱 [AUTH_PROVIDER] Phone: $phoneNumber');
    print('🔐 [AUTH_PROVIDER] OTP: $otp');
    print('👤 [AUTH_PROVIDER] Profile data: $profileData');

    state = const AuthState(
      status: AuthStatus.loading,
      isLoading: true,
    );

    try {
      print('📞 [AUTH_PROVIDER] Step 1: Verifying OTP...');

      // First verify OTP
      final verifyResult = await _authRepository.verifyOtp(phoneNumber, otp);

      if (verifyResult.isSuccess) {
        print('✅ [AUTH_PROVIDER] OTP verification successful');
        print('🏗️ [AUTH_PROVIDER] Step 2: Creating vendor account...');

        // If OTP is valid, create vendor account with profile data
        final createResult =
            await _authRepository.createVendorAccount(profileData);

        createResult.when(
          success: (authState) {
            print('🎉 [AUTH_PROVIDER] Vendor account created successfully');
            print('👤 [AUTH_PROVIDER] User: ${authState.user?.name}');
            print('🔑 [AUTH_PROVIDER] Auth status: ${authState.status}');
            state = authState;
          },
          failure: (exception) {
            print(
                '❌ [AUTH_PROVIDER] Account creation failed: ${exception.message}');
            state = AuthState(
              status: AuthStatus.error,
              errorMessage: exception.message,
              isLoading: false,
            );
          },
        );
      } else {
        print('❌ [AUTH_PROVIDER] OTP verification failed');
        state = AuthState(
          status: AuthStatus.error,
          errorMessage: 'Invalid OTP. Please try again.',
          isLoading: false,
        );
      }
    } catch (e) {
      print('💥 [AUTH_PROVIDER] Unexpected error: $e');
      print('🔍 [AUTH_PROVIDER] Error type: ${e.runtimeType}');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: 'Sign up failed: ${e.toString()}',
        isLoading: false,
      );
    }
  }
}

/// OTP state model
class OtpState {
  final bool isLoading;
  final bool isOtpSent;
  final String? errorMessage;
  final String? phoneNumber;
  final int? resendAfter;
  final bool canResend;

  const OtpState({
    this.isLoading = false,
    this.isOtpSent = false,
    this.errorMessage,
    this.phoneNumber,
    this.resendAfter,
    this.canResend = true,
  });

  OtpState copyWith({
    bool? isLoading,
    bool? isOtpSent,
    String? errorMessage,
    String? phoneNumber,
    int? resendAfter,
    bool? canResend,
  }) {
    return OtpState(
      isLoading: isLoading ?? this.isLoading,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      errorMessage: errorMessage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      resendAfter: resendAfter,
      canResend: canResend ?? this.canResend,
    );
  }
}

/// OTP state notifier
class OtpNotifier extends StateNotifier<OtpState> {
  final AuthRepository _authRepository;

  OtpNotifier(this._authRepository) : super(const OtpState());

  /// Send OTP to phone number
  Future<void> sendOtp(String phoneNumber) async {
    print('📤 [OTP_PROVIDER] Sending OTP to: +91$phoneNumber');

    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      phoneNumber: phoneNumber,
    );

    final result = await _authRepository.sendOtp(phoneNumber);

    result.when(
      success: (_) {
        print('✅ [OTP_PROVIDER] OTP sent successfully');
        state = state.copyWith(
          isLoading: false,
          isOtpSent: true,
          canResend: false,
          resendAfter: 30, // 30 seconds
        );

        // Start resend timer
        _startResendTimer();
      },
      failure: (exception) {
        print('❌ [OTP_PROVIDER] OTP sending failed: ${exception.message}');
        state = state.copyWith(
          isLoading: false,
          errorMessage: exception.message,
        );
      },
    );
  }

  /// Resend OTP
  Future<void> resendOtp() async {
    print('🔄 [OTP_PROVIDER] Resending OTP...');
    if (state.phoneNumber != null) {
      await sendOtp(state.phoneNumber!);
    } else {
      print('❌ [OTP_PROVIDER] No phone number available for resend');
    }
  }

  /// Start resend timer
  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1), () {});

      if (mounted && state.resendAfter != null && state.resendAfter! > 0) {
        state = state.copyWith(resendAfter: state.resendAfter! - 1);
        return true;
      } else if (mounted) {
        state = state.copyWith(canResend: true, resendAfter: null);
        return false;
      }

      return false;
    });
  }

  /// Clear OTP state
  void clearState() {
    state = const OtpState();
  }

  /// Clear error
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }
}

/// Profile image upload provider
final profileImageUploadProvider =
    StateNotifierProvider<ProfileImageUploadNotifier, AsyncValue<String?>>(
        (ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return ProfileImageUploadNotifier(authRepository);
});

/// Profile image upload notifier
class ProfileImageUploadNotifier extends StateNotifier<AsyncValue<String?>> {
  final AuthRepository _authRepository;

  ProfileImageUploadNotifier(this._authRepository)
      : super(const AsyncValue.data(null));

  /// Upload profile image
  Future<void> uploadImage(String imagePath) async {
    state = const AsyncValue.loading();

    final result = await _authRepository.uploadProfileImage(imagePath);

    result.when(
      success: (imageUrl) {
        state = AsyncValue.data(imageUrl);
      },
      failure: (exception) {
        state = AsyncValue.error(exception, StackTrace.current);
      },
    );
  }

  /// Clear upload state
  void clearState() {
    state = const AsyncValue.data(null);
  }
}

/// KYC documents provider
final kycDocumentsProvider =
    StateNotifierProvider<KycDocumentsNotifier, AsyncValue<List<KycDocument>>>(
        (ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return KycDocumentsNotifier(authRepository);
});

/// KYC documents notifier
class KycDocumentsNotifier
    extends StateNotifier<AsyncValue<List<KycDocument>>> {
  final AuthRepository _authRepository;

  KycDocumentsNotifier(this._authRepository)
      : super(const AsyncValue.loading()) {
    loadDocuments();
  }

  /// Load KYC documents
  Future<void> loadDocuments() async {
    state = const AsyncValue.loading();

    final result = await _authRepository.getKycDocuments();

    result.when(
      success: (documents) {
        state = AsyncValue.data(documents);
      },
      failure: (exception) {
        state = AsyncValue.error(exception, StackTrace.current);
      },
    );
  }

  /// Upload KYC document
  Future<void> uploadDocument({
    required String documentType,
    required String documentNumber,
    required String imagePath,
  }) async {
    final result = await _authRepository.uploadKycDocument(
      documentType: documentType,
      documentNumber: documentNumber,
      imagePath: imagePath,
    );

    result.when(
      success: (document) {
        // Add the new document to the list
        final currentDocuments = state.valueOrNull ?? [];
        final updatedDocuments = [...currentDocuments, document];
        state = AsyncValue.data(updatedDocuments);
      },
      failure: (exception) {
        // Keep current state but could show error via snackbar
      },
    );
  }

  /// Refresh documents
  Future<void> refresh() async {
    await loadDocuments();
  }
}

/// Business hours provider for profile editing
final businessHoursProvider = StateProvider<BusinessHours?>((ref) {
  return null; // Will be initialized when needed
});

/// Form validation providers
final phoneValidationProvider = Provider.family<String?, String>((ref, phone) {
  if (phone.isEmpty) return 'Phone number is required';
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
    return 'Enter a valid 10-digit phone number';
  }
  return null;
});

final otpValidationProvider = Provider.family<String?, String>((ref, otp) {
  if (otp.isEmpty) return 'OTP is required';
  if (otp.length != 4) return 'OTP must be 4 digits';
  if (!RegExp(r'^\d{6}$').hasMatch(otp)) return 'OTP must contain only numbers';
  return null;
});

final emailValidationProvider = Provider.family<String?, String>((ref, email) {
  if (email.isEmpty) return 'Email is required';
  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
});

final nameValidationProvider = Provider.family<String?, String>((ref, name) {
  if (name.isEmpty) return 'Name is required';
  if (name.length < 2) return 'Name must be at least 2 characters';
  if (name.length > 50) return 'Name must be less than 50 characters';
  return null;
});

/// Vendor-specific providers
final vendorOtpProvider =
    FutureProvider.family<OtpResponse, String>((ref, mobile) async {
  final authService = ref.read(authServiceProvider);
  final result = await authService.vendorSendOtp(mobile);

  return result.when(
    success: (response) {
      print(
          '✅ [VENDOR_OTP_PROVIDER] OTP sent successfully: ${response.message}');
      return response;
    },
    failure: (error) {
      print('❌ [VENDOR_OTP_PROVIDER] Failed: $error');
      throw Exception(error);
    },
  );
});

final vendorLoginProvider =
    FutureProvider.family<LoginResponse, Map<String, String>>(
        (ref, params) async {
  final authService = ref.read(authServiceProvider);
  final mobile = params['mobile']!;
  final otp = params['otp']!;

  print('🔐 [VENDOR_LOGIN_PROVIDER] Attempting login for: $mobile');

  final result = await authService.vendorLogin(mobile, otp);

  return result.when(
    success: (response) {
      print('✅ [VENDOR_LOGIN_PROVIDER] Login result: ${response.message}');

      if (response.success && response.user != null) {
        // User is registered and logged in successfully
        print('🎉 [VENDOR_LOGIN_PROVIDER] User authenticated successfully');

        // Update auth state using method
        ref.read(authStateProvider.notifier).setAuthState(AuthState(
              user: response.user,
              accessToken: response.accessToken ?? '',
              refreshToken: response.refreshToken ?? '',
              status: AuthStatus.authenticated,
              isLoading: false,
            ));
      } else {
        // User not registered or login failed
        print('⚠️ [VENDOR_LOGIN_PROVIDER] User not registered or login failed');
      }

      return response;
    },
    failure: (error) {
      print('❌ [VENDOR_LOGIN_PROVIDER] Failed: $error');
      throw Exception(error);
    },
  );
});
