import 'package:bloc/bloc.dart';
import 'package:error_guard/error_guard.dart';

part 'bloc_extensions.dart';

ErrorMessage _resolveMessage(ErrorMessage? errorMessage, Messages? message) =>
    errorMessage ??
    (message != null
        ? ErrorMessage.fromRecord(message)
        : const ErrorMessage.empty());

/// Callback invoked when a [BlocBase] reports a [CheckedException].
typedef CheckedExceptionHandler = void Function(
  BlocBase<dynamic> bloc,
  CheckedException<Object?> exception,
  StackTrace stackTrace,
);

/// Callback invoked when a [BlocBase] reports an [UncheckedError].
typedef UncheckedErrorHandler = void Function(
  BlocBase<dynamic> bloc,
  UncheckedError<Object?> error,
  StackTrace stackTrace,
);

/// Callback invoked when a [BlocBase] reports an error that is neither a
/// [CheckedException] nor an [UncheckedError].
typedef UnknownBlocErrorHandler = void Function(
  BlocBase<dynamic> bloc,
  Object error,
  StackTrace stackTrace,
);

/// A mixin for [BlocObserver] that routes errors reported via `onError` into
/// [onCheckedException], [onUncheckedError], and [onUnknownError].
///
/// Mix into an existing custom [BlocObserver] to preserve your current
/// lifecycle logging while adding structured `error_guard` routing:
/// ```dart
/// class AppBlocObserver extends BlocObserver with ErrorGuardBlocObserverMixin {
///   @override
///   void onCheckedException(
///     BlocBase<dynamic> bloc,
///     CheckedException<Object?> exception,
///     StackTrace stackTrace,
///   ) {
///     // Handle predictable business failure
///   }
///
///   @override
///   void onUncheckedError(
///     BlocBase<dynamic> bloc,
///     UncheckedError<Object?> error,
///     StackTrace stackTrace,
///   ) {
///     // Report programmer / system defect
///   }
/// }
/// ```
mixin ErrorGuardBlocObserverMixin on BlocObserver {
  /// Called when [bloc] reports a [CheckedException] (including any
  /// [CustomCheckedException] subclass).
  void onCheckedException(
    BlocBase<dynamic> bloc,
    CheckedException<Object?> exception,
    StackTrace stackTrace,
  ) {}

  /// Called when [bloc] reports an [UncheckedError] (including any
  /// [CustomUncheckedError] subclass).
  ///
  /// Receives `error.stackTrace` when present, falling back to the
  /// [stackTrace] provided by Bloc.
  void onUncheckedError(
    BlocBase<dynamic> bloc,
    UncheckedError<Object?> error,
    StackTrace stackTrace,
  ) {}

  /// Called when [bloc] reports an error that is not an `error_guard` type.
  void onUnknownError(
    BlocBase<dynamic> bloc,
    Object error,
    StackTrace stackTrace,
  ) {}

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    switch (error) {
      case CheckedException<Object?>():
        onCheckedException(bloc, error, stackTrace);
      case UncheckedError<Object?>():
        onUncheckedError(bloc, error, error.stackTrace ?? stackTrace);
      default:
        onUnknownError(bloc, error, stackTrace);
    }
  }
}

/// A ready-to-use [BlocObserver] that routes errors by `error_guard` type
/// using callbacks and optionally forwards all lifecycle events to a
/// [delegate] observer.
final class ErrorGuardBlocObserver extends BlocObserver
    with ErrorGuardBlocObserverMixin {
  final CheckedExceptionHandler? _onCheckedException;
  final UncheckedErrorHandler? _onUncheckedError;
  final UnknownBlocErrorHandler? _onUnknownError;

  /// An optional existing [BlocObserver] to receive forwarded lifecycle events.
  final BlocObserver? delegate;

  /// Creates an [ErrorGuardBlocObserver].
  const ErrorGuardBlocObserver({
    CheckedExceptionHandler? onCheckedException,
    UncheckedErrorHandler? onUncheckedError,
    UnknownBlocErrorHandler? onUnknownError,
    this.delegate,
  })  : _onCheckedException = onCheckedException,
        _onUncheckedError = onUncheckedError,
        _onUnknownError = onUnknownError;

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    delegate?.onCreate(bloc);
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    delegate?.onEvent(bloc, event);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    delegate?.onChange(bloc, change);
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    delegate?.onTransition(bloc, transition);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    delegate?.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    delegate?.onClose(bloc);
  }

  @override
  void onCheckedException(
    BlocBase<dynamic> bloc,
    CheckedException<Object?> exception,
    StackTrace stackTrace,
  ) {
    _onCheckedException?.call(bloc, exception, stackTrace);
  }

  @override
  void onUncheckedError(
    BlocBase<dynamic> bloc,
    UncheckedError<Object?> error,
    StackTrace stackTrace,
  ) {
    _onUncheckedError?.call(bloc, error, stackTrace);
  }

  @override
  void onUnknownError(
    BlocBase<dynamic> bloc,
    Object error,
    StackTrace stackTrace,
  ) {
    _onUnknownError?.call(bloc, error, stackTrace);
  }
}
