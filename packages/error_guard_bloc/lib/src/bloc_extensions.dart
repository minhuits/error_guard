part of 'error_guard_bloc_observer.dart';

/// A mixin on [BlocBase] (both `Bloc` and `Cubit`) providing structured
/// `error_guard` reporting helpers that respect Bloc's `@protected` `addError`
/// boundary.
mixin ErrorGuardBlocMixin<S> on BlocBase<S> {
  /// Reports a [CheckedException] to this bloc's error stream and observer.
  void addCheckedError<T>({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
    StackTrace? stackTrace,
  }) {
    addError(
      CheckedException<T>.create(
        value: value,
        prefix: prefix,
        errorMessage: _resolveMessage(errorMessage, message),
        cause: cause,
      ),
      stackTrace ?? StackTrace.current,
    );
  }

  /// Reports an [UncheckedError] to this bloc's error stream and observer.
  void addUncheckedError<T>({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
    StackTrace? stackTrace,
  }) {
    final StackTrace trace = stackTrace ?? StackTrace.current;
    addError(
      UncheckedError<T>.create(
        value: value,
        prefix: prefix,
        errorMessage: _resolveMessage(errorMessage, message),
        stackTrace: trace,
        cause: cause,
      ),
      trace,
    );
  }

  /// Reports a `dart:core`-mapped [CheckedException] via [BlocBase.addError].
  void addDartException<T>({
    required T value,
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
    StackTrace? stackTrace,
  }) {
    addError(
      CheckedException<T>.dartCore(
        value: value,
        info: info,
        locale: locale,
        cause: cause,
        offset: offset,
      ),
      stackTrace ?? StackTrace.current,
    );
  }

  /// Reports a `dart:core`-mapped [UncheckedError] via [BlocBase.addError].
  void addDartError<T>({
    required T value,
    required DartErrorMessage info,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
    StackTrace? stackTrace,
  }) {
    final StackTrace trace = stackTrace ?? StackTrace.current;
    addError(
      UncheckedError<T>.dartCore(
        value: value,
        info: info,
        stackTrace: trace,
        locale: locale,
        cause: cause,
        name: name,
        start: start,
        end: end,
        length: length,
      ),
      trace,
    );
  }
}
