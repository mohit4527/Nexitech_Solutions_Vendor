/// Centralized API client configuration
///
/// Contains Dio HTTP client setup with interceptors for authentication,
/// logging, error handling, and token refresh functionality

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'constants.dart';
import 'exceptions.dart';

/// API client provider for dependency injection
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

/// Main API client class using Dio
class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(_baseOptions);
    _setupInterceptors();
  }

  /// Base Dio options
  BaseOptions get _baseOptions => BaseOptions(
        baseUrl: EnvironmentConfig.baseUrl,
        connectTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        sendTimeout: AppConstants.apiTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      );

  /// Setup interceptors for authentication, logging, etc.
  void _setupInterceptors() {
    // Request interceptor for adding auth token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await _addAuthHeader(options);
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logResponse(response);
          handler.next(response);
        },
        onError: (error, handler) {
          _logError(error);
          handler.next(error);
        },
      ),
    );

    // Token refresh interceptor
    _dio.interceptors.add(_TokenInterceptor(_dio, _secureStorage));

    // Add logging interceptor in debug mode
    if (EnvironmentConfig.isDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        error: true,
        logPrint: (obj) => print('[API] $obj'),
      ));
    }
  }

  /// Add authentication header to requests
  Future<void> _addAuthHeader(RequestOptions options) async {
    final token = await _secureStorage.read(key: AppConstants.accessTokenKey);

    print(
        '🔑 [API_CLIENT] Adding auth header for: ${options.method} ${options.path}');
    print(
        '🔑 [API_CLIENT] Token present: ${token != null && token.isNotEmpty}');
    if (token != null && token.length > 20) {
      print('🔑 [API_CLIENT] Token preview: ${token.substring(0, 20)}...');
    }

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      print('🔑 [API_CLIENT] Authorization header set successfully');
    } else {
      print(
          '⚠️ [API_CLIENT] No token available - request will be unauthenticated');
    }
  }

  /// Log successful responses
  void _logResponse(Response<dynamic> response) {
    if (EnvironmentConfig.isDebugMode) {
      print(
          '[API Response] ${response.requestOptions.method} ${response.requestOptions.path}');
      print('[API Response] Status: ${response.statusCode}');
    }
  }

  /// Log error responses
  void _logError(DioException error) {
    if (EnvironmentConfig.isDebugMode) {
      print(
          '[API Error] ${error.requestOptions.method} ${error.requestOptions.path}');
      print('[API Error] ${error.message}');
      if (error.response != null) {
        print('[API Error] Status: ${error.response!.statusCode}');
        print('[API Error] Data: ${error.response!.data}');
      }
    }
  }

  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// Upload file
  Future<Response<T>> upload<T>(
    String path,
    FormData formData, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// Download file
  Future<Response<dynamic>> download(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool deleteOnError = true,
    String lengthHeader = Headers.contentLengthHeader,
    Options? options,
  }) async {
    try {
      return await _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        deleteOnError: deleteOnError,
        lengthHeader: lengthHeader,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    }
  }

  /// Clear stored tokens
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: AppConstants.accessTokenKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
  }

  /// Get current access token
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: AppConstants.accessTokenKey);
  }

  /// Set access token
  Future<void> setAccessToken(String token) async {
    await _secureStorage.write(key: AppConstants.accessTokenKey, value: token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: AppConstants.refreshTokenKey);
  }

  /// Set refresh token
  Future<void> setRefreshToken(String token) async {
    await _secureStorage.write(key: AppConstants.refreshTokenKey, value: token);
  }
}

/// Token refresh interceptor
class _TokenInterceptor extends Interceptor {
  final Dio _dio;
  final FlutterSecureStorage _storage;
  bool _isRefreshing = false;
  final List<RequestOptions> _failedRequests = [];

  _TokenInterceptor(this._dio, this._storage);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshToken =
          await _storage.read(key: AppConstants.refreshTokenKey);

      if (refreshToken != null && !_isRefreshing) {
        _isRefreshing = true;
        _failedRequests.add(err.requestOptions);

        try {
          // Attempt to refresh token
          final response = await _dio.post<Map<String, dynamic>>(
            '/auth/refresh',
            data: {'refresh_token': refreshToken},
            options: Options(headers: {'Authorization': null}),
          );

          final responseData = response.data as Map<String, dynamic>?;
          final newAccessToken = responseData?['access_token'] as String;
          final newRefreshToken = responseData?['refresh_token'] as String?;

          // Store new tokens
          await _storage.write(
              key: AppConstants.accessTokenKey, value: newAccessToken);
          if (newRefreshToken != null) {
            await _storage.write(
                key: AppConstants.refreshTokenKey, value: newRefreshToken);
          }

          // Retry failed requests
          for (final request in _failedRequests) {
            request.headers['Authorization'] = 'Bearer $newAccessToken';
            final response = await _dio.request<dynamic>(
              request.path,
              data: request.data,
              queryParameters: request.queryParameters,
              options: Options(
                method: request.method,
                headers: request.headers,
              ),
            );
            handler.resolve(response);
          }

          _failedRequests.clear();
        } catch (e) {
          // Refresh failed, clear tokens and redirect to login
          await _storage.delete(key: AppConstants.accessTokenKey);
          await _storage.delete(key: AppConstants.refreshTokenKey);

          _failedRequests.clear();
          handler.reject(DioException(
            requestOptions: err.requestOptions,
            error: const TokenExpiredException(),
          ));
        } finally {
          _isRefreshing = false;
        }
      } else if (_isRefreshing) {
        // Add to failed requests queue
        _failedRequests.add(err.requestOptions);
        return;
      } else {
        // No refresh token available
        handler.reject(DioException(
          requestOptions: err.requestOptions,
          error: const UnauthorizedException(),
        ));
      }
    } else {
      handler.next(err);
    }
  }
}

/// API endpoints constants
class ApiEndpoints {
  // Base paths
  static const String auth = '/auth';
  static const String vendor = '/vendor';
  static const String bookings = '/bookings';
  static const String services = '/services';
  static const String staff = '/staff';
  static const String earnings = '/earnings';
  static const String notifications = '/notifications';
  static const String support = '/support';

  // Auth endpoints
  static const String sendOtp = '$auth/send-otp';
  static const String verifyOtp = '$auth/verify-otp';
  static const String refreshToken = '$auth/refresh';
  static const String logout = '$auth/logout';
  static const String register = '$auth/register';

  // Vendor specific auth endpoints
  static const String vendorSendOtp = '$auth/vendor/send-otp';
  static const String vendorLogin = '$auth/vendor/login';
  static const String vendorLogout = '$auth/vendor/logout';

  // Vendor endpoints
  static const String vendorProfile = '$vendor/profile';
  static const String vendorServices = '$vendor/services';
  static const String vendorBookings = '$vendor/bookings';
  static const String vendorStaff = '$vendor/staff';
  static const String vendorEarnings = '$vendor/earnings';
  static const String vendorWithdraw = '$vendor/withdraw';

  // Booking endpoints
  static String bookingById(String id) => '$bookings/$id';
  static String updateBookingStatus(String id) => '$bookings/$id/status';
  static String rescheduleBooking(String id) => '$bookings/$id/reschedule';

  // Service endpoints
  static String serviceById(String id) => '$services/$id';

  // Staff endpoints
  static String staffById(String id) => '$staff/$id';

  // File upload
  static const String uploadImage = '/upload/image';
  static const String uploadDocument = '/upload/document';
}

/// Sample API response structures for reference
/// TODO: Replace with actual API contracts
class ApiResponses {
  // Success response wrapper
  static const Map<String, dynamic> successWrapper = {
    'success': true,
    'message': 'Operation completed successfully',
    'data': <String, dynamic>{}, // Actual data here
  };

  // Error response wrapper
  static const Map<String, dynamic> errorWrapper = {
    'success': false,
    'message': 'Operation failed',
    'errors': <String, dynamic>{}, // Validation errors here
  };

  // Paginated response wrapper
  static const Map<String, dynamic> paginatedWrapper = {
    'success': true,
    'data': <dynamic>[], // Array of items
    'pagination': {
      'current_page': 1,
      'per_page': 20,
      'total': 100,
      'total_pages': 5,
      'has_next': true,
      'has_prev': false,
    },
  };
}
