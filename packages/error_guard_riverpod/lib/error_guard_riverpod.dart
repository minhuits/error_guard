import 'package:error_guard/error_guard.dart';
import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';

/// Callback invoked when a Riverpod provider fails with a [CheckedException].
typedef RiverpodCheckedExceptionHandler = void Function(
  ProviderObserverContext context,
  CheckedException<Object?> exception,
  StackTrace stackTrace,
);

/// Callback invoked when a Riverpod provider fails with an [UncheckedError].
typedef RiverpodUncheckedErrorHandler = void Function(
  ProviderObserverContext context,
  UncheckedError<Object?> error,
  StackTrace stackTrace,
);

/// Callback invoked when a Riverpod provider fails with an error that is
/// neither a [CheckedException] nor an [UncheckedError].
typedef RiverpodUnknownErrorHandler = void Function(
  ProviderObserverContext context,
  Object error,
  StackTrace stackTrace,
);

/// A [ProviderObserver] that routes provider failures reported via
/// [providerDidFail] into [CheckedException], [UncheckedError], and unknown
/// error callbacks.
final class ErrorGuardProviderObserver extends ProviderObserver {
  final RiverpodCheckedExceptionHandler? _onCheckedException;
  final RiverpodUncheckedErrorHandler? _onUncheckedError;
  final RiverpodUnknownErrorHandler? _onUnknownError;

  /// Creates an [ErrorGuardProviderObserver].
  const ErrorGuardProviderObserver({
    RiverpodCheckedExceptionHandler? onCheckedException,
    RiverpodUncheckedErrorHandler? onUncheckedError,
    RiverpodUnknownErrorHandler? onUnknownError,
  })  : _onCheckedException = onCheckedException,
        _onUncheckedError = onUncheckedError,
        _onUnknownError = onUnknownError;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    final Object target = error is ProviderException ? error.exception : error;
    final StackTrace trace =
        error is ProviderException ? error.stackTrace : stackTrace;
    switch (target) {
      case CheckedException<Object?>():
        _onCheckedException?.call(context, target, trace);
      case UncheckedError<Object?>():
        _onUncheckedError?.call(
          context,
          target,
          target.stackTrace ?? trace,
        );
      default:
        _onUnknownError?.call(context, target, trace);
    }
  }
}

/// Structured `error_guard` inspection and branching helpers for [AsyncValue].
extension ErrorGuardAsyncValueX<T> on AsyncValue<T> {
  /// The [CheckedException] carried by this [AsyncValue] if it is an
  /// [AsyncError] containing a [CheckedException] (including wrapped in a
  /// Riverpod 3 [ProviderException]); otherwise `null`.
  CheckedException<Object?>? get checkedExceptionOrNull {
    final AsyncValue<T> current = this;
    if (current is! AsyncError<T>) return null;
    final Object target = current.error is ProviderException
        ? (current.error as ProviderException).exception
        : current.error;
    return target is CheckedException<Object?> ? target : null;
  }

  /// The [UncheckedError] carried by this [AsyncValue] if it is an
  /// [AsyncError] containing an [UncheckedError] (including wrapped in a
  /// Riverpod 3 [ProviderException]); otherwise `null`.
  UncheckedError<Object?>? get uncheckedErrorOrNull {
    final AsyncValue<T> current = this;
    if (current is! AsyncError<T>) return null;
    final Object target = current.error is ProviderException
        ? (current.error as ProviderException).exception
        : current.error;
    return target is UncheckedError<Object?> ? target : null;
  }

  /// Whether this [AsyncValue] holds a [CheckedException].
  bool get hasCheckedException => checkedExceptionOrNull != null;

  /// Whether this [AsyncValue] holds an [UncheckedError].
  bool get hasUncheckedError => uncheckedErrorOrNull != null;

  /// Exhaustively maps this [AsyncValue] into a value of type [R], separating
  /// [CheckedException], [UncheckedError], and unknown errors.
  R whenGuarded<R>({
    required R Function(T data) data,
    required R Function() loading,
    required R Function(
      CheckedException<Object?> exception,
      StackTrace stackTrace,
    ) checkedException,
    required R Function(UncheckedError<Object?> error, StackTrace stackTrace)
        uncheckedError,
    required R Function(Object error, StackTrace stackTrace) unknownError,
  }) =>
      when(
        data: data,
        loading: loading,
        error: (Object error, StackTrace stackTrace) {
          final Object target =
              error is ProviderException ? error.exception : error;
          final StackTrace trace =
              error is ProviderException ? error.stackTrace : stackTrace;
          return switch (target) {
            CheckedException<Object?>() => checkedException(target, trace),
            UncheckedError<Object?>() => uncheckedError(
                target,
                target.stackTrace ?? trace,
              ),
            _ => unknownError(target, trace),
          };
        },
      );
}
