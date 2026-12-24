part of 'fp_error_guard.dart';

/// Functional conversion extensions for any value (both non-null and nullable).
extension FpGuardX<T> on T {
  /// Returns [Left] containing a [CheckedException] if [condition] evaluates to
  /// `true`; otherwise returns [Right] containing this value.
  GuardEither<T, T> toEitherIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    if (condition(this)) {
      return Left<CheckedException<T>, T>(
        toCheckedException(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );
    }
    return Right<CheckedException<T>, T>(this);
  }

  /// Returns [Left] containing a `dart:core`-mapped [CheckedException] if
  /// [condition] evaluates to `true`; otherwise returns [Right] containing this
  /// value.
  GuardEither<T, T> toDartEitherIf(
    bool Function(T value) condition, {
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) {
    if (condition(this)) {
      return Left<CheckedException<T>, T>(
        toDartException(
          info: info,
          locale: locale,
          cause: cause,
          offset: offset,
        ),
      );
    }
    return Right<CheckedException<T>, T>(this);
  }

  /// Returns a [GuardTaskEither] that completes with [Left] if [condition]
  /// evaluates to `true`, or [Right] with this value otherwise.
  GuardTaskEither<T, T> toTaskEitherIf(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      TaskEither<CheckedException<T>, T>.fromEither(
        toEitherIf(
          condition,
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Immediately wraps this value as a [Left] [CheckedException].
  GuardEither<T, R> toLeftChecked<R>({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      Left<CheckedException<T>, R>(
        toCheckedException(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Returns [Left] containing a concrete [CustomCheckedException] built by
  /// [onError] if [condition] evaluates to `true`; otherwise returns [Right]
  /// containing this value.
  CustomGuardEither<E, T>
      toCustomEitherIf<E extends CustomCheckedException<Object?>>(
              bool Function(T value) condition, E Function(T value) onError) =>
          condition(this) ? Left<E, T>(onError(this)) : Right<E, T>(this);

  /// Returns a [CustomGuardTaskEither] failing with [onError] if [condition]
  /// evaluates to `true`; otherwise completing with this value.
  CustomGuardTaskEither<E, T>
      toCustomTaskEitherIf<E extends CustomCheckedException<Object?>>(
              bool Function(T value) condition, E Function(T value) onError) =>
          TaskEither<E, T>.fromEither(toCustomEitherIf<E>(condition, onError));
}

/// Functional null-safety validation and non-nullable type promotion extensions
/// for nullable values.
extension NullableFpGuardX<T extends Object> on T? {
  /// Returns [Left] containing a [CheckedException] if this value is `null`;
  /// otherwise returns [Right] promoted to non-nullable [T].
  GuardEither<T?, T> toEitherIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    final T? current = this;
    if (current == null) {
      return Left<CheckedException<T?>, T>(
        current.toCheckedException(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );
    }
    return Right<CheckedException<T?>, T>(current);
  }

  /// Returns [Left] containing a [CheckedException] if this value is `null` or
  /// satisfies [condition]; otherwise returns [Right] promoted to non-nullable
  /// [T].
  GuardEither<T?, T> toEitherIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) {
    final ErrorMessage resolved = _resolveMessage(errorMessage, message);
    return toEitherIfNull(
      prefix: prefix,
      errorMessage: resolved,
      cause: cause,
    ).flatMap((T value) {
      if (condition(value)) {
        return Left<CheckedException<T?>, T>(
          GenericCheckedException<T?>(
            value: value,
            prefix: prefix,
            message: resolved,
            cause: cause,
          ),
        );
      }
      return Right<CheckedException<T?>, T>(value);
    });
  }

  /// Returns a [GuardTaskEither] promoting this nullable value to non-nullable
  /// [T], or failing with [Left] if `null`.
  GuardTaskEither<T?, T> toTaskEitherIfNull({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      TaskEither<CheckedException<T?>, T>.fromEither(
        toEitherIfNull(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Returns a [GuardTaskEither] promoting this nullable value to non-nullable
  /// [T], or failing with [Left] if `null` or if [condition] is `true`.
  GuardTaskEither<T?, T> toTaskEitherIfOrNull(
    bool Function(T value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      TaskEither<CheckedException<T?>, T>.fromEither(
        toEitherIfOrNull(
          condition,
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Returns [Left] containing a concrete [CustomCheckedException] built by
  /// [onNull] if this value is `null`; otherwise returns [Right] promoted to
  /// non-nullable [T].
  CustomGuardEither<E, T>
      toCustomEitherIfNull<E extends CustomCheckedException<Object?>>(
          E Function() onNull) {
    final T? current = this;
    return current == null ? Left<E, T>(onNull()) : Right<E, T>(current);
  }

  /// Returns [Left] containing a concrete [CustomCheckedException] built by
  /// [onError] if this value is `null` or satisfies [condition]; otherwise
  /// returns [Right] promoted to non-nullable [T].
  CustomGuardEither<E, T>
      toCustomEitherIfOrNull<E extends CustomCheckedException<Object?>>(
          bool Function(T value) condition, E Function(T? value) onError) {
    final T? current = this;
    if (current == null || condition(current)) {
      return Left<E, T>(onError(current));
    }
    return Right<E, T>(current);
  }

  /// Returns a [CustomGuardTaskEither] promoting this nullable value to
  /// non-nullable [T], or failing with [onNull] if `null`.
  CustomGuardTaskEither<E, T>
      toCustomTaskEitherIfNull<E extends CustomCheckedException<Object?>>(
              E Function() onNull) =>
          TaskEither<E, T>.fromEither(toCustomEitherIfNull<E>(onNull));

  /// Returns a [CustomGuardTaskEither] promoting this nullable value to
  /// non-nullable [T], or failing with [onError] if `null` or if [condition]
  /// is `true`.
  CustomGuardTaskEither<E, T>
      toCustomTaskEitherIfOrNull<E extends CustomCheckedException<Object?>>(
              bool Function(T value) condition, E Function(T? value) onError) =>
          TaskEither<E, T>.fromEither(
            toCustomEitherIfOrNull<E>(condition, onError),
          );
}

/// Bridges [Option] values into [GuardEither] and [GuardTaskEither].
extension OptionGuardX<T> on Option<T> {
  /// Converts [Some] to [Right] and [None] to [Left] carrying a
  /// [CheckedException].
  GuardEither<Option<T>, T> toGuardEither({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      toEither(
        () => toCheckedException(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Converts this [Option] into a [GuardTaskEither].
  GuardTaskEither<Option<T>, T> toGuardTaskEither({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      TaskEither<CheckedException<Option<T>>, T>.fromEither(
        toGuardEither(
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: cause,
        ),
      );

  /// Converts [Some] to [Right] and [None] to [Left] carrying a concrete
  /// [CustomCheckedException] built by [onNone].
  CustomGuardEither<E, T>
      toCustomGuardEither<E extends CustomCheckedException<Object?>>(
              E Function() onNone) =>
          toEither(onNone);

  /// Converts this [Option] into a [CustomGuardTaskEither].
  CustomGuardTaskEither<E, T>
      toCustomGuardTaskEither<E extends CustomCheckedException<Object?>>(
              E Function() onNone) =>
          TaskEither<E, T>.fromEither(toEither(onNone));
}

/// Functional helpers directly on [CustomCheckedException] instances.
extension CustomCheckedExceptionFpX<E extends CustomCheckedException<Object?>>
    on E {
  /// Wraps this custom exception as a [Left] in a [CustomGuardEither].
  CustomGuardEither<E, R> toLeft<R>() => Left<E, R>(this);

  /// Wraps this custom exception as a failed [CustomGuardTaskEither].
  CustomGuardTaskEither<E, R> toTaskLeft<R>() => TaskEither<E, R>.left(this);
}

/// Pipeline validation extensions for [GuardResult].
extension EitherGuardX<R> on GuardResult<R> {
  /// Validates the [Right] value with [condition], converting it to [Left]
  /// containing a [CheckedException] if [condition] evaluates to `true`.
  GuardResult<R> guardIf(
    bool Function(R value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      flatMap((R value) {
        if (condition(value)) {
          return Left<CheckedException<Object?>, R>(
            CheckedException<Object?>.create(
              value: value,
              prefix: prefix,
              errorMessage: _resolveMessage(errorMessage, message),
              cause: cause,
            ),
          );
        }
        return Right<CheckedException<Object?>, R>(value);
      });
}

/// Pipeline validation extensions for [GuardTask].
extension TaskEitherGuardX<R> on GuardTask<R> {
  /// Validates the resolved [Right] value with [condition], converting it to
  /// [Left] containing a [CheckedException] if [condition] evaluates to `true`.
  GuardTask<R> guardIf(
    bool Function(R value) condition, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      flatMap(
        (R value) => TaskEither<CheckedException<Object?>, R>.fromEither(
          Right<CheckedException<Object?>, R>(value).guardIf(
            condition,
            prefix: prefix,
            errorMessage: _resolveMessage(errorMessage, message),
            cause: cause,
          ),
        ),
      );
}

/// Converts [Future] values into [GuardTask] using [FpErrorGuard.runAsync].
extension FutureFpGuardX<T> on Future<T> {
  /// Wraps this future into a [GuardTask] that catches [CheckedException] and
  /// [Exception] into [Left] while allowing [Error] / [UncheckedError] to
  /// propagate.
  GuardTask<T> toGuardTaskEither({
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) =>
      FpErrorGuard.runAsync(
        () => this,
        prefix: prefix,
        errorMessage: _resolveMessage(errorMessage, message),
      );
}
