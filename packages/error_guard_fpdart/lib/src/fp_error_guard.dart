import 'package:error_guard/error_guard.dart';
import 'package:fpdart/fpdart.dart';

part 'fp_extensions.dart';
part 'fp_typedefs.dart';

ErrorMessage _resolveMessage(ErrorMessage? errorMessage, Messages? message) =>
    errorMessage ??
    (message != null
        ? ErrorMessage.fromRecord(message)
        : const ErrorMessage.empty());

/// Functional execution guards that preserve the `error_guard` boundary
/// between [CheckedException] and [UncheckedError] / [Error].
///
/// Unlike raw `Either.tryCatch` or `TaskEither.tryCatch`, [FpErrorGuard] only
/// captures predictable failures ([CheckedException] and standard [Exception])
/// into [Left], while intentionally allowing programmer defects ([Error] and
/// [UncheckedError]) to propagate uncaught.
abstract final class FpErrorGuard {
  /// Executes [action] synchronously and returns a [GuardResult].
  ///
  /// - If [action] throws a [CheckedException], it is returned directly in
  ///   [Left].
  /// - If [action] throws any other [Exception], it is wrapped in a
  ///   [CheckedException] with [prefix], [errorMessage], and `cause` set to the
  ///   original exception.
  /// - Any [Error] (including [UncheckedError]) is not caught and propagates.
  static GuardResult<R> run<R>(
    R Function() action, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) {
    try {
      return Right<CheckedException<Object?>, R>(action());
    } on CheckedException<Object?> catch (e) {
      return Left<CheckedException<Object?>, R>(e);
    } on Exception catch (e) {
      return Left<CheckedException<Object?>, R>(
        CheckedException<Object?>.create(
          value: e,
          prefix: prefix,
          errorMessage: _resolveMessage(errorMessage, message),
          cause: e,
        ),
      );
    }
  }

  /// Wraps an asynchronous [action] in a [GuardTask].
  ///
  /// - If [action] throws a [CheckedException], it is returned directly in
  ///   [Left].
  /// - If [action] throws any other [Exception], it is wrapped in a
  ///   [CheckedException] with [prefix], [errorMessage], and `cause` set to the
  ///   original exception.
  /// - Any [Error] (including [UncheckedError]) is not caught and propagates.
  static GuardTask<R> runAsync<R>(
    Future<R> Function() action, {
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) {
    final ErrorMessage resolved = _resolveMessage(errorMessage, message);
    return TaskEither<CheckedException<Object?>, R>(() async {
      try {
        return Right<CheckedException<Object?>, R>(await action());
      } on CheckedException<Object?> catch (e) {
        return Left<CheckedException<Object?>, R>(e);
      } on Exception catch (e) {
        return Left<CheckedException<Object?>, R>(
          CheckedException<Object?>.create(
            value: e,
            prefix: prefix,
            errorMessage: resolved,
            cause: e,
          ),
        );
      }
    });
  }
}
