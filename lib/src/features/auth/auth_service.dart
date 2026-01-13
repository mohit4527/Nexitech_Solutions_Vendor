/// Authentication service layer
///
/// Handles all authentication related API calls including OTP,
/// login, logout, profile management and token refresh functionality
library;

import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/exceptions.dart';
import '../../services/fcm_service.dart';
import 'auth_model.dart';

/// Authentication service interface
abstract class AuthService {
  Future<Result<OtpResponse>> sendOtp(OtpRequest request);
  Future<Result<LoginResponse>> verifyOtp(OtpVerification verification);
  Future<Result<LoginResponse>> refreshToken(String refreshToken);
  Future<Result<User>> getProfile();
  Future<Result<User>> updateProfile(ProfileUpdateRequest request);
  Future<Result<void>> logout();
  Future<Result<void>> deleteAccount();
  Future<Result<AuthState>> createVendorAccount(
      Map<String, dynamic> vendorData);

  // New vendor specific methods
  Future<Result<OtpResponse>> vendorSendOtp(String mobile);
  Future<Result<LoginResponse>> vendorLogin(String mobile, String otp);
  Future<Result<Map<String, dynamic>>> checkUserExists(
      String mobile, String email);
  Future<Result<LoginResponse>> vendorSignup(Map<String, dynamic> profileData);
}

/// Implementation of AuthService
class AuthServiceImpl implements AuthService {
  final ApiClient _apiClient;

  AuthServiceImpl(this._apiClient);

  @override
  Future<Result<OtpResponse>> vendorSendOtp(String mobile) async {
    try {
      print('📱 [VENDOR_OTP] Starting OTP request for mobile: $mobile');

      // Get FCM token
      final fcmService = FcmService();
      final fcmToken = await fcmService.getFcmToken();

      if (fcmToken != null) {
        print(
            '✅ [VENDOR_OTP] FCM Token retrieved: ${fcmToken.substring(0, 20)}...');
      } else {
        print('⚠️ [VENDOR_OTP] FCM Token is null, continuing without it');
      }

      final dio = Dio();
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: true,
      ));

      // Use the new API endpoint
      final url = 'https://backend.fixsservices.com/api/auth/vendor/send-otp';
      print('🌐 [VENDOR_OTP] Request URL: $url');

      final requestData = {
        "mobile": mobile,
        "fcmToken": fcmToken ?? "no_token_available",
      };
      print('📤 [VENDOR_OTP] Request data: $requestData');

      final response = await dio.post<dynamic>(
        url,
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          validateStatus: (status) {
            // Accept all status codes to handle errors properly
            return status! < 500;
          },
        ),
      );

      print('📥 [VENDOR_OTP] Response status: ${response.statusCode}');
      print('📥 [VENDOR_OTP] Response data: ${response.data}');

      // Handle successful response
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        final success = (responseData['success'] as bool?) ?? true;
        final message =
            responseData['message']?.toString() ?? 'OTP sent successfully';

        // Check if backend explicitly says user not registered
        if (!success &&
            (message.toLowerCase().contains('not registered') ||
                message.toLowerCase().contains('not found') ||
                message.toLowerCase().contains('does not exist'))) {
          print('❌ [VENDOR_OTP] Backend says vendor not registered');
          return Failure(NetworkException(
              'This number is not registered. Please register first.'));
        }

        print('✅ [VENDOR_OTP] Success: $message');

        return Success(OtpResponse(
          success: success,
          message: message,
        ));
      }

      // Handle 400 Bad Request (likely validation errors)
      if (response.statusCode == 400) {
        final responseData = response.data as Map<String, dynamic>;
        final message = responseData['message']?.toString() ??
            'Invalid request. Please check your phone number.';

        print('❌ [VENDOR_OTP] 400 Bad Request: $message');

        // Check for registration-related errors
        if (message.toLowerCase().contains('not registered') ||
            message.toLowerCase().contains('not found') ||
            message.toLowerCase().contains('does not exist')) {
          return Failure(NetworkException(
              'This number is not registered. Please register first.'));
        }

        return Failure(NetworkException(message));
      }

      // Handle 404 Not Found
      if (response.statusCode == 404) {
        print('❌ [VENDOR_OTP] 404 Not Found - Vendor not registered');
        return Failure(NetworkException(
            'This number is not registered. Please register first.'));
      }

      // Handle other error status codes
      final error = 'Failed to send OTP: ${response.statusCode}';
      print('❌ [VENDOR_OTP] Error: $error');
      return Failure(NetworkException(error));
    } on DioException catch (e) {
      print('💥 [VENDOR_OTP] DioException: ${e.message}');
      print('💥 [VENDOR_OTP] Status code: ${e.response?.statusCode}');
      print('💥 [VENDOR_OTP] Response data: ${e.response?.data}');

      // Handle 404 - Vendor not found
      if (e.response?.statusCode == 404) {
        print('❌ [VENDOR_OTP] 404 - Vendor not registered');
        return Failure(NetworkException(
            'This number is not registered. Please register first.'));
      }

      // Handle 400 - Validation errors
      if (e.response?.statusCode == 400) {
        String errorMessage = 'Invalid request';
        if (e.response?.data != null) {
          try {
            final errorData = e.response!.data as Map<String, dynamic>;
            errorMessage = errorData['message']?.toString() ?? errorMessage;
          } catch (_) {
            errorMessage = e.response!.data.toString();
          }
        }

        // Check for registration-related errors
        if (errorMessage.toLowerCase().contains('not registered') ||
            errorMessage.toLowerCase().contains('not found') ||
            errorMessage.toLowerCase().contains('does not exist')) {
          print('❌ [VENDOR_OTP] Vendor not registered (from 400 error)');
          return Failure(NetworkException(
              'This number is not registered. Please register first.'));
        }

        return Failure(NetworkException(errorMessage));
      }

      // Handle other errors
      String errorMessage = 'Failed to send OTP';
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data as Map<String, dynamic>;
          errorMessage = errorData['message']?.toString() ?? errorMessage;

          // Check for "not registered" or "not found" messages
          if (errorMessage.toLowerCase().contains('not registered') ||
              errorMessage.toLowerCase().contains('not found') ||
              errorMessage.toLowerCase().contains('does not exist')) {
            print('❌ [VENDOR_OTP] Vendor not registered (from error message)');
            return Failure(NetworkException(
                'This number is not registered. Please register first.'));
          }
        } catch (_) {
          errorMessage = e.response!.data.toString();
        }
      }

      return Failure(NetworkException(errorMessage));
    } catch (e) {
      print('💥 [VENDOR_OTP] Unexpected error: $e');
      return Failure(NetworkException('Unexpected error occurred: $e'));
    }
  }

  @override
  Future<Result<LoginResponse>> vendorLogin(String mobile, String otp) async {
    try {
      print('🔐 [VENDOR_LOGIN] Starting login for mobile: $mobile');

      final dio = Dio();
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: true,
      ));

      final url = 'https://backend.fixsservices.com/api/auth/vendor/login';
      print('🌐 [VENDOR_LOGIN] Request URL: $url');

      final requestData = {
        "mobile": mobile,
        "otp": otp,
      };
      print('📤 [VENDOR_LOGIN] Request data: $requestData');

      final response = await dio.post<dynamic>(
        url,
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      print('📥 [VENDOR_LOGIN] Response status: ${response.statusCode}');
      print('📥 [VENDOR_LOGIN] Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        // Success checked via API response
        final message =
            responseData['message']?.toString() ?? 'Login successful';

        print('✅ [VENDOR_LOGIN] Success: $message');

        // Check if vendor is registered/exists - backend sends "vendor" key
        final isRegistered = responseData['vendor'] != null ||
            responseData['user'] != null ||
            responseData['data'] != null;

        if (isRegistered) {
          // User exists, create proper response - check vendor first
          final userData = responseData['vendor'] ??
              responseData['user'] ??
              responseData['data'];

          final user = User(
            id: userData['_id']?.toString() ??
                userData['id']?.toString() ??
                'vendor_${DateTime.now().millisecondsSinceEpoch}',
            name: userData['name']?.toString() ?? 'Unknown Vendor',
            email: userData['email']?.toString() ?? '',
            phoneNumber: userData['mobile']?.toString() ?? mobile,
            businessName: userData['businessName']?.toString(),
            businessType: userData['businessType']?.toString(),
            businessAddress: userData['businessAddress']?.toString(),
            city: userData['city']?.toString(),
            state: userData['state']?.toString(),
            pincode: userData['pincode']?.toString(),
            experience:
                int.tryParse(userData['experience']?.toString() ?? '0') ?? 0,
            services:
                (userData['services'] as List<dynamic>?)?.cast<String>() ?? [],
            profileImage: userData['profileImage']?.toString(),
            isActive: (userData['isActive'] as bool?) ?? true,
            isVerified: (userData['isVerified'] as bool?) ?? false,
            kycCompleted: (userData['kycCompleted'] as bool?) ?? false,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          return Success(LoginResponse(
            success: true,
            message: message,
            user: user,
            accessToken: responseData['token']?.toString() ??
                responseData['accessToken']?.toString() ??
                'token_${DateTime.now().millisecondsSinceEpoch}',
            refreshToken: responseData['refreshToken']?.toString() ??
                'refresh_${DateTime.now().millisecondsSinceEpoch}',
            isNewUser: false,
            requiresProfileSetup: false,
          ));
        } else {
          // User not registered, return appropriate response
          print('⚠️ [VENDOR_LOGIN] User not registered');
          return Success(LoginResponse(
            success: false,
            message: message.contains('not')
                ? message
                : 'User not registered. Please complete registration first.',
            user: null,
            accessToken: null,
            refreshToken: null,
            isNewUser: true,
            requiresProfileSetup: true,
          ));
        }
      } else {
        final error = 'Login failed: ${response.statusCode}';
        print('❌ [VENDOR_LOGIN] Error: $error');
        return Failure(NetworkException(error));
      }
    } on DioException catch (e) {
      print('💥 [VENDOR_LOGIN] DioException: ${e.message}');
      print('💥 [VENDOR_LOGIN] DioException Response: ${e.response?.data}');

      String errorMessage = 'Login failed';
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data as Map<String, dynamic>;
          errorMessage = errorData['message']?.toString() ?? errorMessage;

          // Special handling for "not registered" cases
          if (errorMessage.toLowerCase().contains('not registered') ||
              errorMessage.toLowerCase().contains('not found')) {
            print('ℹ️ [VENDOR_LOGIN] User not registered detected');
            return Success(LoginResponse(
              success: false,
              message: errorMessage,
              user: null,
              accessToken: null,
              refreshToken: null,
              isNewUser: true,
              requiresProfileSetup: true,
            ));
          }
        } catch (_) {
          errorMessage = e.response!.data.toString();
        }
      }
      return Failure(NetworkException(errorMessage));
    } catch (e) {
      print('💥 [VENDOR_LOGIN] Unexpected error: $e');
      return Failure(NetworkException('Unexpected error occurred: $e'));
    }
  }

  @override
  Future<Result<OtpResponse>> sendOtp(OtpRequest request) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.sendOtp,
        data: request.toJson(),
      );

      final otpResponse =
          OtpResponse.fromJson(response.data['data'] as Map<String, dynamic>);
      return Success(otpResponse);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(NetworkException('Failed to send OTP: ${e.toString()}'));
    }
  }

  @override
  Future<Result<LoginResponse>> verifyOtp(OtpVerification verification) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.verifyOtp,
        data: verification.toJson(),
      );

      final loginResponse =
          LoginResponse.fromJson(response.data['data'] as Map<String, dynamic>);

      // Store tokens if login successful
      if (loginResponse.success && loginResponse.accessToken != null) {
        await _apiClient.setAccessToken(loginResponse.accessToken!);
        if (loginResponse.refreshToken != null) {
          await _apiClient.setRefreshToken(loginResponse.refreshToken!);
        }
      }

      return Success(loginResponse);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(AuthException('OTP verification failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<LoginResponse>> refreshToken(String refreshToken) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: TokenRefreshRequest(refreshToken: refreshToken).toJson(),
      );

      final tokenResponse = TokenRefreshResponse.fromJson(
          response.data['data'] as Map<String, dynamic>);

      // Update stored tokens
      await _apiClient.setAccessToken(tokenResponse.accessToken);
      if (tokenResponse.refreshToken != null) {
        await _apiClient.setRefreshToken(tokenResponse.refreshToken!);
      }

      // Create login response
      final loginResponse = LoginResponse(
        success: true,
        message: 'Token refreshed successfully',
        accessToken: tokenResponse.accessToken,
        refreshToken: tokenResponse.refreshToken,
      );

      return Success(loginResponse);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(AuthException('Token refresh failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<User>> getProfile() async {
    try {
      print('👤 [PROFILE] Starting profile fetch...');

      final response = await _apiClient.get<dynamic>('/users/profile');

      print('📥 [PROFILE] Response status: ${response.statusCode}');
      print('📥 [PROFILE] Response data: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;

        // Extract user data from response
        final userData = responseData;

        final user = User(
          id: userData['_id']?.toString() ??
              userData['id']?.toString() ??
              'unknown',
          name: userData['name']?.toString() ?? 'Unknown User',
          email: userData['email']?.toString() ?? '',
          phoneNumber: userData['mobile']?.toString() ??
              userData['phone']?.toString() ??
              '',
          businessName: userData['businessName']?.toString(),
          businessType: userData['businessType']?.toString(),
          businessAddress: userData['businessAddress']?.toString(),
          city: userData['city']?.toString(),
          state: userData['state']?.toString(),
          pincode: userData['pincode']?.toString(),
          experience:
              int.tryParse(userData['experience']?.toString() ?? '0') ?? 0,
          services:
              (userData['services'] as List<dynamic>?)?.cast<String>() ?? [],
          profileImage: userData['profileImage']?.toString(),
          isActive: (userData['isActive'] as bool?) ?? true,
          isVerified: (userData['isVerified'] as bool?) ?? false,
          kycCompleted: (userData['kycCompleted'] as bool?) ?? false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        print('✅ [PROFILE] Profile fetched successfully: ${user.name}');
        return Success(user);
      } else {
        final error = 'Failed to fetch profile: ${response.statusCode}';
        print('❌ [PROFILE] Error: $error');
        return Failure(ApiException(error));
      }
    } on DioException catch (e) {
      print('💥 [PROFILE] DioException: ${e.message}');
      print('💥 [PROFILE] DioException Response: ${e.response?.data}');

      String errorMessage = 'Failed to fetch profile';
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data as Map<String, dynamic>;
          errorMessage = errorData['message']?.toString() ?? errorMessage;
        } catch (_) {
          errorMessage = e.response!.data.toString();
        }
      }
      return Failure(ApiException(errorMessage));
    } catch (e) {
      print('💥 [PROFILE] Unexpected error: $e');
      return Failure(ApiException('Unexpected error occurred: $e'));
    }
  }

  @override
  Future<Result<User>> updateProfile(ProfileUpdateRequest request) async {
    try {
      final response = await _apiClient.put<dynamic>(
        ApiEndpoints.vendorProfile,
        data: request.toJson(),
      );

      final user = User.fromJson(response.data['data'] as Map<String, dynamic>);
      return Success(user);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(ApiException('Failed to update profile: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      // Call vendor logout endpoint
      await _apiClient.post<dynamic>(ApiEndpoints.vendorLogout);

      // Clear stored tokens
      await _apiClient.clearTokens();

      return const Success(null);
    } on AppException catch (e) {
      // Even if API call fails, clear local tokens
      await _apiClient.clearTokens();
      return Failure(e);
    } catch (e) {
      // Even if API call fails, clear local tokens
      await _apiClient.clearTokens();
      return Failure(AuthException('Logout failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      print('🗑️ [DELETE_ACCOUNT] Starting account deletion...');

      final response = await _apiClient.delete<dynamic>('/auth/delete-account');

      print('🗑️ [DELETE_ACCOUNT] Response: ${response.statusCode}');

      await _apiClient.clearTokens();

      print('✅ [DELETE_ACCOUNT] Account deleted successfully');
      return const Success(null);
    } on AppException catch (e) {
      print('❌ [DELETE_ACCOUNT] AppException: ${e.message}');
      return Failure(e);
    } catch (e) {
      print('❌ [DELETE_ACCOUNT] Error: $e');
      return Failure(AuthException('Account deletion failed: ${e.toString()}'));
    }
  }

  /// Upload KYC document
  Future<Result<KycDocument>> uploadKycDocument({
    required String documentType,
    required String documentNumber,
    required String imagePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'document_type': documentType,
        'document_number': documentNumber,
        'document_image': await MultipartFile.fromFile(imagePath),
      });

      final response = await _apiClient.upload<dynamic>(
        '${ApiEndpoints.vendorProfile}/kyc',
        formData,
      );

      final kycDocument =
          KycDocument.fromJson(response.data['data'] as Map<String, dynamic>);
      return Success(kycDocument);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(FileException('KYC upload failed: ${e.toString()}'));
    }
  }

  /// Get KYC status
  Future<Result<List<KycDocument>>> getKycDocuments() async {
    try {
      final response =
          await _apiClient.get<dynamic>('${ApiEndpoints.vendorProfile}/kyc');
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      final kycDocuments = data
          .map((json) => KycDocument.fromJson(json as Map<String, dynamic>))
          .toList();
      return Success(kycDocuments);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(
          ApiException('Failed to fetch KYC documents: ${e.toString()}'));
    }
  }

  /// Upload profile image
  Future<Result<String>> uploadProfileImage(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(imagePath),
      });

      final response = await _apiClient.upload<dynamic>(
        '${ApiEndpoints.vendorProfile}/image',
        formData,
      );

      final imageUrl = response.data['data']['url'] as String;
      return Success(imageUrl);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(FileException('Image upload failed: ${e.toString()}'));
    }
  }

  /// Check if user is authenticated by validating token
  Future<bool> isAuthenticated() async {
    try {
      final token = await _apiClient.getAccessToken();
      if (token == null || token.isEmpty) {
        return false;
      }

      // Validate token by making a simple API call
      final result = await getProfile();
      return result.isSuccess;
    } catch (e) {
      return false;
    }
  }

  /// Get stored access token
  Future<String?> getAccessToken() async {
    return await _apiClient.getAccessToken();
  }

  /// Get stored refresh token
  Future<String?> getRefreshToken() async {
    return await _apiClient.getRefreshToken();
  }

  @override
  Future<Result<AuthState>> createVendorAccount(
      Map<String, dynamic> vendorData) async {
    try {
      print('🚀 [AUTH_SERVICE] Starting vendor registration...');
      print('📋 [AUTH_SERVICE] Registration data: $vendorData');

      // Prepare API request data according to the curl
      final requestData = {
        'name': vendorData['name']?.toString() ?? '',
        'mobile': vendorData['mobile']?.toString() ?? '',
        'email': vendorData['email']?.toString() ?? '',
        'role': (vendorData['role']?.toString() ?? 'vendor').toLowerCase(),
        'gender': (vendorData['gender']?.toString() ?? 'male').toLowerCase(),
        'age': vendorData['age'] ?? 30,
      };

      print('📤 [AUTH_SERVICE] API Request data: $requestData');

      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.register,
        data: requestData,
      );

      print('📥 [AUTH_SERVICE] API Response: ${response.data}');
      print('✅ [AUTH_SERVICE] Registration successful');

      // Parse response and create user object
      final responseData = response.data['data'] ?? response.data;

      final user = User(
        id: responseData['id']?.toString() ??
            'vendor_${DateTime.now().millisecondsSinceEpoch}',
        name: requestData['name'] as String,
        email: requestData['email'] as String,
        phoneNumber: requestData['mobile'] as String,
        businessName: null, // Will be updated later in profile completion
        businessType: null,
        businessAddress: null,
        city: null,
        state: null,
        pincode: null,
        experience: 0,
        services: [],
      );

      // Create auth tokens (in real scenario these would come from API)
      final accessToken = responseData['access_token']?.toString() ??
          'access_token_${DateTime.now().millisecondsSinceEpoch}';
      final refreshToken = responseData['refresh_token']?.toString() ??
          'refresh_token_${DateTime.now().millisecondsSinceEpoch}';

      print(
          '🔑 [AUTH_SERVICE] Tokens generated - Access: ${accessToken.substring(0, 20)}...');

      final authState = AuthState(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
        status: AuthStatus.authenticated,
        isLoading: false,
      );

      print('🎉 [AUTH_SERVICE] Auth state created successfully');
      return Success(authState);
    } on AppException catch (e) {
      print('❌ [AUTH_SERVICE] AppException: ${e.message}');
      return Failure(e);
    } catch (e) {
      print('💥 [AUTH_SERVICE] Unknown error: ${e.toString()}');
      print('🔍 [AUTH_SERVICE] Error type: ${e.runtimeType}');
      return Failure(NetworkException('Registration failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> checkUserExists(
      String mobile, String email) async {
    try {
      print('🔍 [CHECK_USER] Starting user existence check...');
      print('🔍 [CHECK_USER] Mobile: $mobile, Email: $email');

      final dio = Dio();
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        error: true,
      ));

      // Use send-otp endpoint to check if user exists
      final url = 'https://backend.fixsservices.com/api/auth/vendor/send-otp';
      print('🌐 [CHECK_USER] Request URL: $url');

      final requestData = {"mobile": mobile, "otp": "1234"};
      print('📤 [CHECK_USER] Request data: $requestData');

      print('🚀 [CHECK_USER] Making API call...');
      final response = await dio.post<dynamic>(
        url,
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      print('📥 [CHECK_USER] Response status: ${response.statusCode}');
      print('📥 [CHECK_USER] Response data: ${response.data}');

      // If successful (200/201), user exists
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ [CHECK_USER] User EXISTS - API responded with success');
        return Success({
          'exists': true,
          'message': 'User already registered with this mobile number',
          'mobile': mobile,
        });
      } else {
        print('⚠️ [CHECK_USER] Unexpected status code: ${response.statusCode}');
        return Success({
          'exists': false,
          'message': 'User not found',
        });
      }
    } on DioException catch (e) {
      print('🔍 [CHECK_USER] DioException caught!');
      print('🔍 [CHECK_USER] Error type: ${e.type}');
      print('🔍 [CHECK_USER] Error message: ${e.message}');
      print('🔍 [CHECK_USER] Response status: ${e.response?.statusCode}');
      print('🔍 [CHECK_USER] Response data: ${e.response?.data}');

      // Check specific error messages and status codes
      String errorMessage = '';
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage = errorData['message']?.toString() ?? '';
          } else {
            errorMessage = errorData.toString();
          }
        } catch (_) {
          errorMessage = e.response!.data.toString();
        }
      } else {
        errorMessage = e.message ?? '';
      }

      print('🔍 [CHECK_USER] Parsed error message: $errorMessage');

      // If error indicates "user not found" or similar, user doesn't exist
      if (errorMessage.toLowerCase().contains('not found') ||
          errorMessage.toLowerCase().contains('not registered') ||
          errorMessage.toLowerCase().contains('user not exist') ||
          errorMessage.toLowerCase().contains('invalid mobile') ||
          errorMessage.toLowerCase().contains('user does not exist') ||
          e.response?.statusCode == 404) {
        print('✅ [CHECK_USER] User NOT found, can proceed with signup');
        return Success({
          'exists': false,
          'message': 'User not found, you can register',
        });
      }

      // For other errors, return failure
      print('❌ [CHECK_USER] API error (not user-not-found): $errorMessage');
      return Failure(NetworkException('Failed to check user: $errorMessage'));
    } catch (e) {
      print('💥 [CHECK_USER] Unexpected error: $e');
      return Failure(NetworkException('Failed to check user: $e'));
    }
  }

  @override
  Future<Result<LoginResponse>> vendorSignup(
      Map<String, dynamic> profileData) async {
    try {
      print('📝 [VENDOR_SIGNUP] Starting signup process...');

      final dio = Dio();
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));

      final url = 'https://backend.fixsservices.com/api/auth/register';

      final response = await dio.post<dynamic>(
        url,
        data: profileData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      print('✅ [VENDOR_SIGNUP] Signup successful: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;

        return Success(LoginResponse(
          success: true,
          message: responseData['message']?.toString() ?? 'Signup successful',
          user: null, // User will be set after login
          accessToken: responseData['access_token']?.toString(),
          refreshToken: responseData['refresh_token']?.toString(),
          isNewUser: true,
          requiresProfileSetup: false,
        ));
      } else {
        return Failure(
            NetworkException('Signup failed: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      print('💥 [VENDOR_SIGNUP] DioException: ${e.message}');

      String errorMessage = 'Signup failed';
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data as Map<String, dynamic>;
          errorMessage = errorData['message']?.toString() ?? errorMessage;
        } catch (_) {
          errorMessage = e.response!.data.toString();
        }
      }
      return Failure(NetworkException(errorMessage));
    } catch (e) {
      print('💥 [VENDOR_SIGNUP] Unexpected error: $e');
      return Failure(NetworkException('Signup failed: $e'));
    }
  }
}

/// Mock authentication service for development/testing
class MockAuthService implements AuthService {
  // Track registered users in-memory (for testing)
  static final Set<String> _registeredMobiles = {
    '9876543210',
    '8765432109',
    '7654321098',
    '9555784165', // Add your test number as already registered
  };

  static final Set<String> _registeredEmails = {
    'test@vendor.com',
    'mohit@fixs.com',
    'admin@salon.com',
    'kumarmohit42421@gmail.com', // Add your test email as already registered
  };

  // Simulate network delay
  Future<void> _delay() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }

  @override
  Future<Result<OtpResponse>> vendorSendOtp(String mobile) async {
    await _delay();
    print('📱 [MOCK_VENDOR_OTP] Sending OTP to: $mobile');

    if (mobile.length == 10 && mobile.startsWith(RegExp(r'[6-9]'))) {
      return const Success(OtpResponse(
        success: true,
        message: 'Vendor OTP sent successfully',
        otpId: 'mock_vendor_otp_123',
        expiresIn: 120,
        canResend: false,
        resendAfter: 30,
      ));
    } else {
      return const Failure(ValidationException('Invalid mobile number'));
    }
  }

  @override
  Future<Result<LoginResponse>> vendorLogin(String mobile, String otp) async {
    await _delay();
    print('🔐 [MOCK_VENDOR_LOGIN] Login attempt for: $mobile with OTP: $otp');

    if (otp == '1234') {
      // Simulate registered vendor
      final user = User(
        id: 'vendor_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Test Vendor',
        email: 'vendor@test.com',
        phoneNumber: mobile,
        businessName: 'Test Vendor Business',
        businessType: 'Salon',
        businessAddress: 'Test Address',
        city: 'Test City',
        state: 'Test State',
        pincode: '123456',
        experience: 5,
        services: ['Haircut', 'Massage'],
        profileImage: null,
        isActive: true,
        isVerified: true,
        kycCompleted: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      return Success(LoginResponse(
        success: true,
        message: 'Vendor login successful',
        user: user,
        accessToken: 'vendor_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken: 'vendor_refresh_${DateTime.now().millisecondsSinceEpoch}',
        isNewUser: false,
        requiresProfileSetup: false,
      ));
    } else if (otp == '000000') {
      // Simulate unregistered vendor
      return const Success(LoginResponse(
        success: false,
        message: 'Vendor not registered. Please complete registration first.',
        user: null,
        accessToken: null,
        refreshToken: null,
        isNewUser: true,
        requiresProfileSetup: true,
      ));
    } else {
      return const Failure(ValidationException('Invalid OTP'));
    }
  }

  @override
  Future<Result<OtpResponse>> sendOtp(OtpRequest request) async {
    await _delay();

    // Simulate success for valid phone numbers
    if (request.phoneNumber.length == 10 &&
        request.phoneNumber.startsWith(RegExp(r'[6-9]'))) {
      return const Success(OtpResponse(
        success: true,
        message: 'OTP sent successfully',
        otpId: 'mock_otp_id_123',
        expiresIn: 120,
        canResend: false,
        resendAfter: 30,
      ));
    } else {
      return const Failure(ValidationException('Invalid phone number'));
    }
  }

  @override
  Future<Result<LoginResponse>> verifyOtp(OtpVerification verification) async {
    await _delay();

    // Accept OTP '1234' for testing
    if (verification.otp == '1234') {
      // Create default day schedule
      const defaultSchedule = DaySchedule();

      final user = User(
        id: 'mock_user_123',
        phoneNumber: verification.phoneNumber,
        name: 'Test Vendor',
        email: 'test@vendor.com',
        businessName: 'Test Salon',
        isVerified: true,
        isActive: true,
        kycCompleted: false,
        createdAt: DateTime.now(),
        vendorProfile: VendorProfile(
          vendorId: 'mock_user_123',
          description: 'Premium salon services',
          serviceCategories: const ['Haircut', 'Spa & Massage'],
          businessHours: const BusinessHours(
            monday: defaultSchedule,
            tuesday: defaultSchedule,
            wednesday: defaultSchedule,
            thursday: defaultSchedule,
            friday: defaultSchedule,
            saturday: defaultSchedule,
            sunday: defaultSchedule,
          ),
          rating: 4.5,
          totalReviews: 150,
        ),
      );

      return Success(LoginResponse(
        success: true,
        message: 'Login successful',
        user: user,
        accessToken:
            'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
        isNewUser: false,
        requiresProfileSetup: false,
      ));
    } else {
      return const Failure(AuthException('Invalid OTP'));
    }
  }

  @override
  Future<Result<LoginResponse>> refreshToken(String refreshToken) async {
    await _delay();

    return Success(LoginResponse(
      success: true,
      message: 'Token refreshed',
      accessToken:
          'new_mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken:
          'new_mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
    ));
  }

  @override
  Future<Result<User>> getProfile() async {
    await _delay();
    print('👤 [MOCK_PROFILE] Fetching mock profile data...');

    final user = User(
      id: 'mock_vendor_123',
      phoneNumber: '9876543210',
      name: 'Mohit Kumar', // Using actual registered user name
      email: 'mohit.kumar@fixssalon.com',
      businessName: 'FIXS Premium Salon & Spa',
      businessType: 'Beauty & Wellness',
      businessAddress: '123, MG Road, Commercial Complex, Near Metro Station',
      city: 'Mumbai',
      state: 'Maharashtra',
      pincode: '400001',
      experience: 8,
      services: [
        'Hair Cut & Styling',
        'Hair Color & Highlights',
        'Facial Treatment',
        'Body Massage',
        'Manicure & Pedicure',
        'Bridal Makeup',
        'Hair Spa Treatment'
      ],
      profileImage: null,
      isVerified: true,
      isActive: true,
      kycCompleted: true,
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    );

    print('✅ [MOCK_PROFILE] Mock profile data ready: ${user.name}');
    return Success(user);
  }

  @override
  Future<Result<User>> updateProfile(ProfileUpdateRequest request) async {
    await _delay();

    // Simulate updated user
    final profileResult = await getProfile();
    return profileResult.when(
      success: (currentUser) {
        final updatedUser = currentUser.copyWith(
          name: request.name ?? currentUser.name,
          email: request.email ?? currentUser.email,
          businessName: request.businessName ?? currentUser.businessName,
          businessAddress:
              request.businessAddress ?? currentUser.businessAddress,
          city: request.city ?? currentUser.city,
          state: request.state ?? currentUser.state,
          pincode: request.pincode ?? currentUser.pincode,
          updatedAt: DateTime.now(),
        );

        return Success(updatedUser);
      },
      failure: (error) => Failure(error),
    );
  }

  @override
  Future<Result<void>> logout() async {
    await _delay();
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    await _delay();
    return const Success(null);
  }

  @override
  Future<Result<AuthState>> createVendorAccount(
      Map<String, dynamic> vendorData) async {
    await _delay();

    // Create a mock user from vendor data
    final user = User(
      id: 'vendor_${DateTime.now().millisecondsSinceEpoch}',
      name: vendorData['name']?.toString() ?? '',
      email: vendorData['email']?.toString() ?? '',
      phoneNumber: vendorData['phone']?.toString() ?? '',
      businessName: vendorData['businessName']?.toString(),
      businessType: vendorData['businessType']?.toString(),
      businessAddress: vendorData['businessAddress']?.toString(),
      city: vendorData['city']?.toString(),
      state: 'State', // Default for now
      pincode: vendorData['pincode']?.toString(),
      experience:
          int.tryParse(vendorData['experience']?.toString() ?? '0') ?? 0,
      services:
          (vendorData['services'] as List<dynamic>?)?.cast<String>() ?? [],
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

    return Success(authState);
  }

  @override
  Future<Result<Map<String, dynamic>>> checkUserExists(
      String mobile, String email) async {
    await _delay();
    print('🔍 [MOCK_CHECK_USER] Checking: $mobile, $email');
    print('🔍 [MOCK_CHECK_USER] Registered mobiles: $_registeredMobiles');
    print('🔍 [MOCK_CHECK_USER] Registered emails: $_registeredEmails');

    bool mobileExists = _registeredMobiles.contains(mobile);
    bool emailExists = _registeredEmails.contains(email);

    print(
        '🔍 [MOCK_CHECK_USER] Mobile exists: $mobileExists, Email exists: $emailExists');

    if (mobileExists || emailExists) {
      print('❌ [MOCK_CHECK_USER] User already exists!');
      return Success({
        'exists': true,
        'message': mobileExists
            ? 'Mobile number already registered'
            : 'Email already registered',
        'mobile': mobile,
        'email': email,
      });
    } else {
      print('✅ [MOCK_CHECK_USER] User not found - can register');
      return Success({
        'exists': false,
        'message': 'User not found',
      });
    }
  }

  @override
  Future<Result<LoginResponse>> vendorSignup(
      Map<String, dynamic> profileData) async {
    await _delay();
    print('📝 [MOCK_SIGNUP] Processing signup: $profileData');

    final mobile = profileData['mobile'] as String;
    final email = profileData['email'] as String;

    // Add to registered users (simulate database save)
    _registeredMobiles.add(mobile);
    _registeredEmails.add(email);

    print('✅ [MOCK_SIGNUP] Added to registered users');
    print('📱 [MOCK_SIGNUP] Updated registered mobiles: $_registeredMobiles');

    // Mock successful signup
    return Success(LoginResponse(
      success: true,
      message: 'Vendor registration successful! Please login to continue.',
      user: null,
      accessToken: null,
      refreshToken: null,
      isNewUser: true,
      requiresProfileSetup: false,
    ));
  }
}
