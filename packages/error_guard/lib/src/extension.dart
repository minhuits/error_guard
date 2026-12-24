part of 'error_base_exception.dart';

/// Declarative conversion and conditional throwing extensions for any value
/// (both non-null and nullable).
extension ErrorGuardX<T> on T {
  /// Converts this value into a [CheckedException].
  ///
  /// Uses [prefix] to categorize the failure and optional [errorMessage] and
  /// [cause] for structured debugging context. Legacy [message] records are
  /// automatically converted to [ErrorMessage].
  CheckedException<T> toCheckedException({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    return GenericCheckedException<T>(
      value: this,
      prefix: prefix,
      message: _resolveErrorMessage(errorMessage, message),
      cause: cause,
    );
  }

  /// Converts this value into an [UncheckedError].
  ///
  /// Automatically captures [StackTrace.current] when [stackTrace] is omitted.
  UncheckedError<T> toUncheckedError({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) {
    return GenericUncheckedError<T>(
      value: this,
      prefix: prefix,
      message: _resolveErrorMessage(errorMessage, message),
      stackTrace: stackTrace ?? StackTrace.current,
      cause: cause,
    );
  }

  /// Converts this value into a `dart:core`-mapped [CheckedException].
  ///
  /// Supports Dart 3.10+ dot shorthands for [info] (for example, `.format`).
  CheckedException<T> toDartException({
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) {
    return CheckedException.dartCore(
      value: this,
      info: info,
      locale: locale,
      cause: cause,
      offset: offset,
    );
  }

  /// Converts this value into a `dart:core`-mapped [UncheckedError].
  ///
  /// Supports Dart 3.10+ dot shorthands for [info] (for example, `.outOfRange`).
  /// Automatically captures [StackTrace.current] when [stackTrace] is omitted.
  UncheckedError<T> toDartError({
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) {
    return UncheckedError.dartCore(
      value: this,
      info: info,
      stackTrace: stackTrace ?? StackTrace.current,
      locale: locale,
      cause: cause,
      name: name,
      start: start,
      end: end,
      length: length,
    );
  }

  /// Throws a [CheckedException] if [condition] evaluates to `true`; otherwise
  /// returns this value unchanged.
  T throwCheckedIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    if (condition(this)) {
      throw toCheckedException(
        prefix: prefix,
        errorMessage: _resolveErrorMessage(errorMessage, message),
        cause: cause,
      );
    }
    return this;
  }

  /// Throws an [UncheckedError] if [condition] evaluates to `true`; otherwise
  /// returns this value unchanged.
  T throwUncheckedIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) {
    if (condition(this)) {
      throw toUncheckedError(
        prefix: prefix,
        errorMessage: _resolveErrorMessage(errorMessage, message),
        stackTrace: stackTrace,
        cause: cause,
      );
    }
    return this;
  }

  /// Throws a `dart:core`-mapped [CheckedException] if [condition] evaluates
  /// to `true`; otherwise returns this value unchanged.
  T throwDartExceptionIf(
    bool Function(T value) condition, {
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) {
    if (condition(this)) {
      throw toDartException(
        info: info,
        locale: locale,
        cause: cause,
        offset: offset,
      );
    }
    return this;
  }

  /// Throws a `dart:core`-mapped [UncheckedError] if [condition] evaluates to
  /// `true`; otherwise returns this value unchanged.
  T throwDartErrorIf(
    bool Function(T value) condition, {
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) {
    if (condition(this)) {
      throw toDartError(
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
    return this;
  }
}

/// Null-safety validation and non-nullable type promotion extensions for
/// nullable values.
extension NullableErrorGuardX<T extends Object> on T? {
  /// Throws a [CheckedException] if this value is `null`; otherwise returns
  /// the value promoted to non-nullable [T].
  T throwCheckedIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    final T? current = this;
    if (current == null) {
      throw GenericCheckedException<T?>(
        value: current,
        prefix: prefix,
        message: _resolveErrorMessage(errorMessage, message),
        cause: cause,
      );
    }
    return current;
  }

  /// Throws a [CheckedException] if this value is `null` or satisfies
  /// [condition]; otherwise returns the value promoted to non-nullable [T].
  T throwCheckedIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    final ErrorMessage resolved = _resolveErrorMessage(errorMessage, message);
    final T value = throwCheckedIfNull(
      prefix: prefix,
      errorMessage: resolved,
      cause: cause,
    );

    if (condition(value)) {
      throw GenericCheckedException<T>(
        value: value,
        prefix: prefix,
        message: resolved,
        cause: cause,
      );
    }

    return value;
  }

  /// Throws an [UncheckedError] if this value is `null`; otherwise returns
  /// the value promoted to non-nullable [T].
  T throwUncheckedIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) {
    final T? current = this;
    if (current == null) {
      throw GenericUncheckedError<T?>(
        value: current,
        prefix: prefix,
        message: _resolveErrorMessage(errorMessage, message),
        stackTrace: stackTrace ?? StackTrace.current,
        cause: cause,
      );
    }
    return current;
  }

  /// Throws an [UncheckedError] if this value is `null` or satisfies
  /// [condition]; otherwise returns the value promoted to non-nullable [T].
  T throwUncheckedIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) {
    final ErrorMessage resolved = _resolveErrorMessage(errorMessage, message);
    final T value = throwUncheckedIfNull(
      prefix: prefix,
      errorMessage: resolved,
      stackTrace: stackTrace,
      cause: cause,
    );

    if (condition(value)) {
      throw GenericUncheckedError<T>(
        value: value,
        prefix: prefix,
        message: resolved,
        stackTrace: stackTrace ?? StackTrace.current,
        cause: cause,
      );
    }

    return value;
  }
}
