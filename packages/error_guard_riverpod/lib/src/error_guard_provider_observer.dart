import 'package:error_guard/error_guard.dart';
import 'package:riverpod/riverpod.dart';

/// Callback invoked when a Riverpod provider fails with a [CheckedException].
typedef RiverpodCheckedExceptionHandler = void Function(
  ProviderBase<Object?> provider,
  CheckedException<Object?> exception,
  StackTrace stackTrace,
  ProviderContainer container,
);

/// Callback invoked when a Riverpod provider fails with an [UncheckedError].
typedef RiverpodUncheckedErrorHandler = void Function(
  ProviderBase<Object?> provider,
  UncheckedError<Object?> error,
  StackTrace stackTrace,
  ProviderContainer container,
);

/// Callback invoked when a Riverpod provider fails with an error that is
/// neither a [CheckedException] nor an [UncheckedError].
typedef RiverpodUnknownErrorHandler = void Function(
  ProviderBase<Object?> provider,
  Object error,
  StackTrace stackTrace,
  ProviderContainer container,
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
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    switch (error) {
      case CheckedException<Object?>():
        _onCheckedException?.call(provider, error, stackTrace, container);
      case UncheckedError<Object?>():
        _onUncheckedError?.call(
          provider,
          error,
          error.stackTrace ?? stackTrace,
          container,
        );
      default:
        _onUnknownError?.call(provider, error, stackTrace, container);
    }
  }
}

/// Structured `error_guard` inspection and branching helpers for [AsyncValue].
extension ErrorGuardAsyncValueX<T> on AsyncValue<T> {
  /// The [CheckedException] carried by this [AsyncValue] if it is an
  /// [AsyncError] containing a [CheckedException]; otherwise `null`.
  CheckedException<Object?>? get checkedExceptionOrNull => switch (this) {
        AsyncError<T>(error: final CheckedException<Object?> ex) => ex,
        _ => null,
      };

  /// The [UncheckedError] carried by this [AsyncValue] if it is an
  /// [AsyncError] containing an [UncheckedError]; otherwise `null`.
  UncheckedError<Object?>? get uncheckedErrorOrNull => switch (this) {
        AsyncError<T>(error: final UncheckedError<Object?> err) => err,
        _ => null,
      };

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
        error: (Object error, StackTrace stackTrace) => switch (error) {
          CheckedException<Object?>() => checkedException(error, stackTrace),
          UncheckedError<Object?>() => uncheckedError(
              error,
              error.stackTrace ?? stackTrace,
            ),
          _ => unknownError(error, stackTrace),
        },
      );
}
