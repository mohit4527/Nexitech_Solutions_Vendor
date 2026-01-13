/// Application-wide exception handling
///
/// Contains custom exception classes and error handling utilities
/// for consistent error management throughout the app

import 'package:dio/dio.dart';

/// Base application exception
abstract class AppException implements Exception {
  const AppException(this.message, [this.prefix]);

  final String message;
  final String? prefix;

  @override
  String toString() {
    return '$prefix$message';
  }
}

/// Network related exceptions
class NetworkException extends AppException {
  const NetworkException([String? message])
      : super(message ?? 'Network error occurred', '[Network Error]: ');
}

class NoInternetException extends AppException {
  const NoInternetException([String? message])
      : super(message ?? 'No internet connection', '[No Internet]: ');
}

class TimeoutException extends AppException {
  const TimeoutException([String? message])
      : super(message ?? 'Request timeout', '[Timeout]: ');
}

/// API related exceptions
class ApiException extends AppException {
  const ApiException(String message, [this.statusCode])
      : super(message, '[API Error]: ');

  final int? statusCode;

  @override
  String toString() {
    return '$prefix$message${statusCode != null ? ' (Status: $statusCode)' : ''}';
  }
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([String? message])
      : super(message ?? 'Unauthorized access', '[Unauthorized]: ');
}

class ForbiddenException extends AppException {
  const ForbiddenException([String? message])
      : super(message ?? 'Access forbidden', '[Forbidden]: ');
}

class NotFoundException extends AppException {
  const NotFoundException([String? message])
      : super(message ?? 'Resource not found', '[Not Found]: ');
}

class ServerException extends AppException {
  const ServerException([String? message])
      : super(message ?? 'Server error occurred', '[Server Error]: ');
}

/// Authentication related exceptions
class AuthException extends AppException {
  const AuthException(String message) : super(message, '[Auth Error]: ');
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException([String? message])
      : super(message ?? 'Invalid credentials provided');
}

class TokenExpiredException extends AuthException {
  const TokenExpiredException([String? message])
      : super(message ?? 'Authentication token expired');
}

class AccountDisabledException extends AuthException {
  const AccountDisabledException([String? message])
      : super(message ?? 'Account has been disabled');
}

/// Validation related exceptions
class ValidationException extends AppException {
  const ValidationException(String message, [this.field])
      : super(message, '[Validation Error]: ');

  final String? field;

  @override
  String toString() {
    return '$prefix$message${field != null ? ' (Field: $field)' : ''}';
  }
}

class RequiredFieldException extends ValidationException {
  const RequiredFieldException(String field)
      : super('$field is required', field);
}

class InvalidFormatException extends ValidationException {
  const InvalidFormatException(String field, [String? message])
      : super(message ?? 'Invalid format for $field', field);
}

class InvalidLengthException extends ValidationException {
  const InvalidLengthException(String field, int minLength, [int? maxLength])
      : super(
            maxLength != null
                ? '$field must be between $minLength and $maxLength characters'
                : '$field must be at least $minLength characters',
            field);
}

/// File related exceptions
class FileException extends AppException {
  const FileException(String message) : super(message, '[File Error]: ');
}

class FileNotSelectedException extends FileException {
  const FileNotSelectedException([String? message])
      : super(message ?? 'No file selected');
}

class FileSizeException extends FileException {
  const FileSizeException([String? message])
      : super(message ?? 'File size exceeds limit');
}

class UnsupportedFileTypeException extends FileException {
  const UnsupportedFileTypeException([String? message])
      : super(message ?? 'Unsupported file type');
}

/// Cache related exceptions
class CacheException extends AppException {
  const CacheException(String message) : super(message, '[Cache Error]: ');
}

class CacheNotAvailableException extends CacheException {
  const CacheNotAvailableException([String? message])
      : super(message ?? 'Cache not available');
}

/// Location related exceptions
class LocationException extends AppException {
  const LocationException(String message)
      : super(message, '[Location Error]: ');
}

class LocationPermissionDeniedException extends LocationException {
  const LocationPermissionDeniedException([String? message])
      : super(message ?? 'Location permission denied');
}

class LocationServiceDisabledException extends LocationException {
  const LocationServiceDisabledException([String? message])
      : super(message ?? 'Location service is disabled');
}

/// Utility class for error handling
class ErrorHandler {
  static AppException handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NetworkException('Connection error occurred');

      case DioExceptionType.badResponse:
        return _handleResponseError(error.response);

      case DioExceptionType.cancel:
        return const NetworkException('Request was cancelled');

      case DioExceptionType.unknown:
        return const NetworkException('Unknown network error');

      default:
        return const NetworkException('Unexpected error occurred');
    }
  }

  static AppException _handleResponseError(Response<dynamic>? response) {
    if (response == null) {
      return const ServerException('No response from server');
    }

    final statusCode = response.statusCode;
    final message = _extractErrorMessage(response.data);

    switch (statusCode) {
      case 400:
        return ApiException(message ?? 'Bad request', statusCode);
      case 401:
        return const UnauthorizedException();
      case 403:
        return const ForbiddenException();
      case 404:
        return const NotFoundException();
      case 422:
        return ValidationException(message ?? 'Validation failed');
      case 500:
      case 502:
      case 503:
      case 504:
        return const ServerException();
      default:
        return ApiException(
            message ?? 'Request failed with status $statusCode', statusCode);
    }
  }

  static String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;

    if (responseData is Map<String, dynamic>) {
      // Try different common error message keys
      const errorKeys = ['message', 'error', 'detail', 'msg'];

      for (final key in errorKeys) {
        if (responseData.containsKey(key)) {
          final value = responseData[key];
          if (value is String) return value;
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
        }
      }

      // Check for validation errors
      if (responseData.containsKey('errors') && responseData['errors'] is Map) {
        final errors = responseData['errors'] as Map<String, dynamic>;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
      }
    }

    if (responseData is String) {
      return responseData;
    }

    return null;
  }

  /// Get user-friendly error message
  static String getUserFriendlyMessage(Exception error) {
    if (error is AppException) {
      return error.message;
    }

    if (error is DioException) {
      final appError = handleDioError(error);
      return appError.message;
    }

    // Handle other common exceptions
    if (error.toString().contains('SocketException')) {
      return 'No internet connection available';
    }

    if (error.toString().contains('FormatException')) {
      return 'Invalid data format received';
    }

    return 'An unexpected error occurred';
  }

  /// Log error for debugging
  static void logError(Exception error, [StackTrace? stackTrace]) {
    // TODO: Implement proper logging (Firebase Crashlytics, etc.)
    print('Error: $error');
    if (stackTrace != null) {
      print('StackTrace: $stackTrace');
    }
  }
}

/// Result class for handling success/failure states
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

class Failure<T> extends Result<T> {
  const Failure(this.exception);
  final AppException exception;
}

/// Extension methods for Result
extension ResultExtension<T> on Result<T> {
  /// Check if result is success
  bool get isSuccess => this is Success<T>;

  /// Check if result is failure
  bool get isFailure => this is Failure<T>;

  /// Get data if success, null otherwise
  T? get dataOrNull => isSuccess ? (this as Success<T>).data : null;

  /// Get exception if failure, null otherwise
  AppException? get exceptionOrNull =>
      isFailure ? (this as Failure<T>).exception : null;

  /// Get data or throw exception
  T get data {
    return switch (this) {
      Success<T>(data: final data) => data,
      Failure<T>(exception: final exception) => throw exception,
    };
  }

  /// Handle success and failure cases
  R when<R>({
    required R Function(T data) success,
    required R Function(AppException exception) failure,
  }) {
    return switch (this) {
      Success<T>(data: final data) => success(data),
      Failure<T>(exception: final exception) => failure(exception),
    };
  }

  /// Map the success value
  Result<R> map<R>(R Function(T) mapper) {
    return switch (this) {
      Success<T>(data: final data) => Success(mapper(data)),
      Failure<T>(exception: final exception) => Failure(exception),
    };
  }

  /// Handle only success case
  Result<T> onSuccess(void Function(T data) callback) {
    if (this is Success<T>) {
      callback((this as Success<T>).data);
    }
    return this;
  }

  /// Handle only failure case
  Result<T> onFailure(void Function(AppException exception) callback) {
    if (this is Failure<T>) {
      callback((this as Failure<T>).exception);
    }
    return this;
  }
}
