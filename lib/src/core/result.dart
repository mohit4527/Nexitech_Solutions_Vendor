/// Result wrapper for handling success and failure states
///
/// A generic result type that encapsulates either a successful result
/// or a failure with an exception, inspired by Rust's Result type
library;

import 'exceptions.dart';

/// Generic result wrapper for operations that can succeed or fail
sealed class Result<T> {
  const Result();

  /// Create a successful result
  const factory Result.success(T value) = Success<T>;

  /// Create a failed result
  const factory Result.failure(AppException exception) = Failure<T>;

  /// Check if result is successful
  bool get isSuccess => this is Success<T>;

  /// Check if result is failure
  bool get isFailure => this is Failure<T>;

  /// Get the success value or null
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>() => null,
      };

  /// Get the failure exception or null
  AppException? get exceptionOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:final exception) => exception,
      };

  /// Pattern matching for result handling
  R when<R>({
    required R Function(T value) success,
    required R Function(AppException exception) failure,
  }) {
    return switch (this) {
      Success<T>(:final value) => success(value),
      Failure<T>(:final exception) => failure(exception),
    };
  }

  /// Map the success value to another type
  Result<R> map<R>(R Function(T value) mapper) {
    return switch (this) {
      Success<T>(:final value) => Result.success(mapper(value)),
      Failure<T>(:final exception) => Result.failure(exception),
    };
  }

  /// FlatMap for chaining operations
  Result<R> flatMap<R>(Result<R> Function(T value) mapper) {
    return switch (this) {
      Success<T>(:final value) => mapper(value),
      Failure<T>(:final exception) => Result.failure(exception),
    };
  }

  /// Handle errors and provide a default value
  T valueOr(T defaultValue) {
    return switch (this) {
      Success<T>(:final value) => value,
      Failure<T>() => defaultValue,
    };
  }

  /// Handle errors with a function
  T valueOrElse(T Function(AppException exception) defaultValue) {
    return switch (this) {
      Success<T>(:final value) => value,
      Failure<T>(:final exception) => defaultValue(exception),
    };
  }
}

/// Success result containing a value
final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  bool operator ==(Object other) {
    return other is Success<T> && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

/// Failure result containing an exception
final class Failure<T> extends Result<T> {
  const Failure(this.exception);

  final AppException exception;

  @override
  bool operator ==(Object other) {
    return other is Failure<T> && other.exception == exception;
  }

  @override
  int get hashCode => exception.hashCode;

  @override
  String toString() => 'Failure($exception)';
}

/// Extension methods for Result with Future
extension FutureResult<T> on Future<Result<T>> {
  /// Convert Future<Result<T>> to Future<T> by throwing on failure
  Future<T> unwrap() async {
    final result = await this;
    return result.when(
      success: (value) => value,
      failure: (exception) => throw exception,
    );
  }

  /// Handle both success and failure cases asynchronously
  Future<R> whenAsync<R>({
    required Future<R> Function(T value) success,
    required Future<R> Function(AppException exception) failure,
  }) async {
    final result = await this;
    return result.when(
      success: (value) => success(value),
      failure: (exception) => failure(exception),
    );
  }
}

/// Extension methods for working with nullable values
extension ResultNullable<T> on T? {
  /// Convert nullable to Result
  Result<T> toResult([AppException? exception]) {
    if (this != null) {
      return Result.success(this as T);
    } else {
      return Result.failure(
          exception ?? const ServerException('Value is null'));
    }
  }
}

/// Utility functions for Result
class ResultUtils {
  /// Combine multiple results into a single result containing a list
  static Result<List<T>> combine<T>(List<Result<T>> results) {
    final List<T> values = [];

    for (final result in results) {
      switch (result) {
        case Success<T>(:final value):
          values.add(value);
        case Failure<T>(:final exception):
          return Result.failure(exception);
      }
    }

    return Result.success(values);
  }

  /// Execute an operation and wrap it in a Result
  static Result<T> tryExecute<T>(T Function() operation) {
    try {
      return Result.success(operation());
    } on AppException catch (e) {
      return Result.failure(e);
    } catch (e) {
      return Result.failure(ServerException(e.toString()));
    }
  }

  /// Execute an async operation and wrap it in a Result
  static Future<Result<T>> tryExecuteAsync<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await operation();
      return Result.success(result);
    } on AppException catch (e) {
      return Result.failure(e);
    } catch (e) {
      return Result.failure(ServerException(e.toString()));
    }
  }
}
