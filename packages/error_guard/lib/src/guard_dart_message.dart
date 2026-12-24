part of 'guard_base.dart';

/// Predefined `dart:core` [Exception] templates with standard prefixes and
/// default English messages.
enum DartExceptionMessage {
  /// Corresponds to [FormatException].
  format(
    prefix: 'Format',
    message: 'The provided value does not match the expected format.',
  );

  /// The exception prefix name.
  final String prefix;

  /// The default English description message.
  final String message;

  const DartExceptionMessage({required this.prefix, required this.message});
}

extension _DartExceptionMessageX on DartExceptionMessage {
  GenericCheckedException<T> _create<T>(
    T value, {
    int? offset,
    String? locale,
    Object? cause,
  }) {
    return switch (this) {
      DartExceptionMessage.format => _FormatException<T>(
          value: value,
          prefix: prefix,
          message: ErrorMessage(message, locale: locale),
          cause: cause,
          offset: offset,
        ),
    };
  }
}

/// Predefined `dart:core` [Error] templates with standard prefixes and
/// default English messages.
enum DartErrorMessage {
  /// Corresponds to [AssertionError].
  assertion(prefix: 'Assertion', message: 'Assertion failed.'),

  /// Corresponds to [TypeError].
  type(prefix: 'Type', message: 'Unexpected type encountered.'),

  /// Corresponds to [ArgumentError].
  argument(prefix: 'Argument', message: 'Invalid argument provided.'),

  /// Corresponds to [RangeError].
  outOfRange(prefix: 'Range', message: 'Value out of valid range.'),

  /// Corresponds to [IndexError].
  outOfIndex(prefix: 'Index', message: 'Index out of bounds.'),

  /// Corresponds to [NoSuchMethodError].
  noSuchMethodNotFound(prefix: 'NoSuchMethod', message: 'Method not found.'),

  /// Corresponds to [UnsupportedError].
  unsupported(
    prefix: 'Unsupported',
    message: 'The operation is not supported.',
  ),

  /// Corresponds to [UnimplementedError].
  unimplemented(
    prefix: 'Unimplemented',
    message: 'The feature is not implemented yet.',
  ),

  /// Corresponds to [StateError].
  state(prefix: 'State', message: 'Invalid object state for this operation.'),

  /// Corresponds to [ConcurrentModificationError].
  concurrentModification(
    prefix: 'ConcurrentModification',
    message: 'Collection was modified during iteration.',
  ),

  /// Corresponds to [OutOfMemoryError].
  outOfMemory(prefix: 'OutOfMemory', message: 'System ran out of memory.'),

  /// Corresponds to [StackOverflowError].
  stackOverflow(
    prefix: 'StackOverflow',
    message: 'Recursive call limit exceeded.',
  ),

  /// Corresponds to [ParallelWaitError].
  parallelWait(
    prefix: 'ParallelWait',
    message: 'One or more parallel operations failed.',
  );

  /// The error prefix name.
  final String prefix;

  /// The default English description message.
  final String message;

  const DartErrorMessage({required this.prefix, required this.message});
}

extension _DartErrorMessageX on DartErrorMessage {
  GenericUncheckedError<T> _create<T>(
    T value, {
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) {
    return switch (this) {
      DartErrorMessage.argument => _ArgumentError<T>(
          value: value,
          prefix: prefix,
          message: ErrorMessage(message, locale: locale),
          stackTrace: stackTrace,
          cause: cause,
          name: name,
        ),
      DartErrorMessage.outOfRange ||
      DartErrorMessage.outOfIndex =>
        _OutOfError<T>(
          value: value,
          prefix: prefix,
          message: ErrorMessage(message, locale: locale),
          stackTrace: stackTrace,
          cause: cause,
          name: name,
          start: start,
          end: end,
          length: length,
        ),
      _ => GenericUncheckedError<T>(
          value: value,
          prefix: prefix,
          message: ErrorMessage(message, locale: locale),
          stackTrace: stackTrace,
          cause: cause,
        ),
    };
  }
}
