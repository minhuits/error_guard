part of 'error_base_exception.dart';

/// Asynchronous conditional throwing extensions for [Future] values.
extension FutureErrorGuardX<T> on Future<T> {
  /// Awaits this future and throws a [CheckedException] if [condition]
  /// evaluates to `true`; otherwise completes with the resolved value.
  Future<T> throwCheckedIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) async {
    final T value = await this;
    return value.throwCheckedIf(
      condition,
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      cause: cause,
    );
  }

  /// Awaits this future and throws an [UncheckedError] if [condition]
  /// evaluates to `true`; otherwise completes with the resolved value.
  Future<T> throwUncheckedIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) async {
    final T value = await this;
    return value.throwUncheckedIf(
      condition,
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      stackTrace: stackTrace,
      cause: cause,
    );
  }

  /// Awaits this future and throws a `dart:core`-mapped [CheckedException] if
  /// [condition] evaluates to `true`; otherwise completes with the resolved
  /// value.
  Future<T> throwDartExceptionIf(
    bool Function(T value) condition, {
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) async {
    final T value = await this;
    return value.throwDartExceptionIf(
      condition,
      info: info,
      locale: locale,
      cause: cause,
      offset: offset,
    );
  }

  /// Awaits this future and throws a `dart:core`-mapped [UncheckedError] if
  /// [condition] evaluates to `true`; otherwise completes with the resolved
  /// value.
  Future<T> throwDartErrorIf(
    bool Function(T value) condition, {
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) async {
    final T value = await this;
    return value.throwDartErrorIf(
      condition,
      info: info,
      stackTrace: stackTrace,
      locale: locale,
      cause: cause,
      name: name,
      start: start,
      end: end,
      length: length,
    );
  }
}

/// Asynchronous null-safety validation and type promotion extensions for
/// nullable [Future] values.
extension FutureNullableErrorGuardX<T extends Object> on Future<T?> {
  /// Awaits this future and throws a [CheckedException] if the resolved value
  /// is `null`; otherwise completes with the value promoted to non-nullable
  /// [T].
  Future<T> throwCheckedIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) async {
    final T? value = await this;
    return value.throwCheckedIfNull(
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      cause: cause,
    );
  }

  /// Awaits this future and throws a [CheckedException] if the resolved value
  /// is `null` or satisfies [condition]; otherwise completes with the value
  /// promoted to non-nullable [T].
  Future<T> throwCheckedIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) async {
    final T? value = await this;
    return value.throwCheckedIfOrNull(
      condition,
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      cause: cause,
    );
  }

  /// Awaits this future and throws an [UncheckedError] if the resolved value
  /// is `null`; otherwise completes with the value promoted to non-nullable
  /// [T].
  Future<T> throwUncheckedIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) async {
    final T? value = await this;
    return value.throwUncheckedIfNull(
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      stackTrace: stackTrace,
      cause: cause,
    );
  }

  /// Awaits this future and throws an [UncheckedError] if the resolved value
  /// is `null` or satisfies [condition]; otherwise completes with the value
  /// promoted to non-nullable [T].
  Future<T> throwUncheckedIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) async {
    final T? value = await this;
    return value.throwUncheckedIfOrNull(
      condition,
      prefix: prefix,
      errorMessage: _resolveErrorMessage(errorMessage, message),
      stackTrace: stackTrace,
      cause: cause,
    );
  }
}
