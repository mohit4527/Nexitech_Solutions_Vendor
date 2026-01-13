/// Authentication repository layer
///
/// Provides abstraction over auth service and handles local storage
/// of authentication state and user data
library;

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../core/exceptions.dart';
import 'auth_model.dart';
import 'auth_service.dart';

/// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepositoryImpl(authService);
});

/// Auth service provider - switches between mock and real implementation
final authServiceProvider = Provider<AuthService>((ref) {
  // Using real API service for production
  final apiClient = ref.watch(apiClientProvider);
  return AuthServiceImpl(apiClient);

  // Mock service for testing
  // return MockAuthService();
});

/// Auth repository interface
abstract class AuthRepository {
  Future<Result<void>> sendOtp(String phoneNumber);
  Future<Result<AuthState>> verifyOtp(String phoneNumber, String otp);
  Future<Result<AuthState>> refreshToken();
  Future<Result<User>> getProfile();
  Future<Result<User>> updateProfile(ProfileUpdateRequest request);
  Future<Result<void>> logout();
  Future<Result<void>> deleteAccount();
  Future<AuthState> getInitialAuthState();
  Future<void> saveAuthState(AuthState authState);
  Future<void> clearAuthState();
  Future<Result<String>> uploadProfileImage(String imagePath);
  Future<Result<List<KycDocument>>> getKycDocuments();
  Future<Result<KycDocument>> uploadKycDocument({
    required String documentType,
    required String documentNumber,
    required String imagePath,
  });
  Future<Result<AuthState>> createVendorAccount(
      Map<String, dynamic> vendorData);
}

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthRepositoryImpl(this._authService);

  @override
  Future<Result<void>> sendOtp(String phoneNumber) async {
    final request = OtpRequest(phoneNumber: phoneNumber);
    final result = await _authService.sendOtp(request);

    return result.when(
      success: (response) {
        if (response.success) {
          return const Success(null);
        } else {
          return Failure(AuthException(response.message));
        }
      },
      failure: (exception) => Failure(exception),
    );
  }

  @override
  Future<Result<AuthState>> verifyOtp(String phoneNumber, String otp) async {
    final verification = OtpVerification(
      phoneNumber: phoneNumber,
      otp: otp,
    );

    final result = await _authService.verifyOtp(verification);

    return result.when(
      success: (response) async {
        if (response.success &&
            response.user != null &&
            response.accessToken != null) {
          final authState = AuthState(
            user: response.user!,
            accessToken: response.accessToken!,
            refreshToken: response.refreshToken,
            status: AuthStatus.authenticated,
            isLoading: false,
          );

          await saveAuthState(authState);
          return Success(authState);
        } else {
          return Failure(AuthException(response.message));
        }
      },
      failure: (exception) => Failure(exception),
    );
  }

  @override
  Future<Result<AuthState>> refreshToken() async {
    try {
      final storedRefreshToken =
          await _secureStorage.read(key: AppConstants.refreshTokenKey);

      if (storedRefreshToken == null) {
        return const Failure(
            TokenExpiredException('No refresh token available'));
      }

      final result = await _authService.refreshToken(storedRefreshToken);

      return result.when(
        success: (response) async {
          if (response.success && response.accessToken != null) {
            // Get current user data
            final currentAuthState = await getInitialAuthState();

            final authState = currentAuthState.copyWith(
              accessToken: response.accessToken,
              refreshToken:
                  response.refreshToken ?? currentAuthState.refreshToken,
              status: AuthStatus.authenticated,
            );

            await saveAuthState(authState);
            return Success(authState);
          } else {
            return Failure(AuthException(response.message));
          }
        },
        failure: (exception) => Failure(exception),
      );
    } catch (e) {
      return Failure(AuthException('Token refresh failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<User>> getProfile() async {
    return await _authService.getProfile();
  }

  @override
  Future<Result<User>> updateProfile(ProfileUpdateRequest request) async {
    final result = await _authService.updateProfile(request);

    return result.when(
      success: (user) async {
        // Update stored auth state with new user data
        final currentAuthState = await getInitialAuthState();
        final updatedAuthState = currentAuthState.copyWith(user: user);
        await saveAuthState(updatedAuthState);
        return Success(user);
      },
      failure: (exception) => Failure(exception),
    );
  }

  @override
  Future<Result<void>> logout() async {
    final result = await _authService.logout();
    await clearAuthState();
    return result;
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final result = await _authService.deleteAccount();
    if (result.isSuccess) {
      await clearAuthState();
    }
    return result;
  }

  @override
  Future<AuthState> getInitialAuthState() async {
    try {
      final accessToken =
          await _secureStorage.read(key: AppConstants.accessTokenKey);
      final storedRefreshToken =
          await _secureStorage.read(key: AppConstants.refreshTokenKey);
      final userDataJson =
          await _secureStorage.read(key: AppConstants.userDataKey);

      if (accessToken != null && userDataJson != null) {
        try {
          final userMap = jsonDecode(userDataJson) as Map<String, dynamic>;
          final user = User.fromJson(userMap);

          return AuthState(
            user: user,
            accessToken: accessToken,
            refreshToken: storedRefreshToken,
            status: AuthStatus.authenticated,
            isLoading: false,
          );
        } catch (e) {
          // JSON parsing failed, return loading to fetch fresh data
          return const AuthState(
            status: AuthStatus.loading,
            isLoading: true,
          );
        }
      }

      return const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    } catch (e) {
      await clearAuthState();
      return const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  @override
  Future<void> saveAuthState(AuthState authState) async {
    try {
      if (authState.accessToken != null) {
        await _secureStorage.write(
          key: AppConstants.accessTokenKey,
          value: authState.accessToken!,
        );
      }

      if (authState.refreshToken != null) {
        await _secureStorage.write(
          key: AppConstants.refreshTokenKey,
          value: authState.refreshToken!,
        );
      }

      if (authState.user != null) {
        final userJson = jsonEncode(authState.user!.toJson());
        await _secureStorage.write(
          key: AppConstants.userDataKey,
          value: userJson,
        );
      }
    } catch (e) {
      throw CacheException('Failed to save auth state: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAuthState() async {
    await _secureStorage.delete(key: AppConstants.accessTokenKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
    await _secureStorage.delete(key: AppConstants.userDataKey);
  }

  /// Upload profile image
  @override
  Future<Result<String>> uploadProfileImage(String imagePath) async {
    if (_authService is AuthServiceImpl) {
      return await _authService.uploadProfileImage(imagePath);
    }

    // Mock implementation
    await Future<void>.delayed(const Duration(seconds: 2));
    return const Success('https://picsum.photos/200/200?random=profile');
  }

  /// Upload KYC document
  @override
  Future<Result<KycDocument>> uploadKycDocument({
    required String documentType,
    required String documentNumber,
    required String imagePath,
  }) async {
    if (_authService is AuthServiceImpl) {
      return await _authService.uploadKycDocument(
        documentType: documentType,
        documentNumber: documentNumber,
        imagePath: imagePath,
      );
    }

    // Mock implementation
    await Future.delayed(const Duration(seconds: 2), () {});
    return Success(KycDocument(
      documentType: documentType,
      documentNumber: documentNumber,
      documentImageUrl: 'https://picsum.photos/400/300?random=doc',
      status: KycStatus.pending,
      uploadedAt: DateTime.now(),
    ));
  }

  /// Get KYC documents
  @override
  Future<Result<List<KycDocument>>> getKycDocuments() async {
    if (_authService is AuthServiceImpl) {
      return await _authService.getKycDocuments();
    }

    // Mock implementation
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return Success([
      KycDocument(
        documentType: 'Aadhaar Card',
        documentNumber: 'XXXX-XXXX-1234',
        documentImageUrl: 'https://picsum.photos/400/300?random=aadhaar',
        status: KycStatus.approved,
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
        verifiedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      KycDocument(
        documentType: 'PAN Card',
        documentNumber: 'ABCDE1234F',
        documentImageUrl: 'https://picsum.photos/400/300?random=pan',
        status: KycStatus.pending,
        uploadedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final accessToken =
        await _secureStorage.read(key: AppConstants.accessTokenKey);
    return accessToken != null && accessToken.isNotEmpty;
  }

  /// Create vendor account
  @override
  Future<Result<AuthState>> createVendorAccount(
      Map<String, dynamic> vendorData) async {
    if (_authService is AuthServiceImpl) {
      return await _authService.createVendorAccount(vendorData);
    }

    // Mock implementation
    await Future<void>.delayed(const Duration(seconds: 2));

    // Create a mock user from vendor data
    final user = User(
      id: 'vendor_${DateTime.now().millisecondsSinceEpoch}',
      name: (vendorData['name'] as String?) ?? '',
      email: (vendorData['email'] as String?) ?? '',
      phoneNumber: (vendorData['phone'] as String?) ?? '',
      businessName: vendorData['businessName'] as String?,
      businessType: vendorData['businessType'] as String?,
      businessAddress: vendorData['businessAddress'] as String?,
      city: vendorData['city'] as String?,
      state: vendorData['state'] as String? ?? 'State',
      pincode: vendorData['pincode'] as String?,
      experience:
          int.tryParse((vendorData['experience'] ?? '0').toString()) ?? 0,
      services: (vendorData['services'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      profileImage: null,
      isActive: true,
      isVerified: false,
      kycCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final authState = AuthState(
      user: user,
      accessToken: 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken:
          'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      status: AuthStatus.authenticated,
      isLoading: false,
    );

    await saveAuthState(authState);
    return Success(authState);
  }
}
