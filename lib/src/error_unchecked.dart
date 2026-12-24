part of 'error_base_exception.dart';

/// An unexpected error caused by programmer mistakes or broken invariants.
///
/// Following Dart's [Error] philosophy, an [UncheckedError] represents a
/// defect that should be fixed in code rather than caught and recovered from.
/// Always captures or preserves a [stackTrace] when available.
sealed class const UncheckedError<T>({
  required super.value,
  required super.prefix,
  super.message = const .empty(),
  @override final StackTrace? stackTrace,
  super.cause,
}) extends BaseException<T> implements Error {
  /// Creates a [GenericUncheckedError] with a custom [prefix] and
  /// [errorMessage].
  ///
  /// The legacy [message] record parameter is still accepted for backwards
  /// compatibility and automatically converted to an [ErrorMessage].
  factory create({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) => GenericUncheckedError<T>(
    value: value,
    prefix: prefix,
    message: _resolveErrorMessage(errorMessage, message),
    stackTrace: stackTrace,
    cause: cause,
  );

  /// Creates an [UncheckedError] mapped to a standard `dart:core` [Error].
  ///
  /// Supports Dart 3.10+ dot shorthands for [info]:
  /// ```dart
  /// final err = UncheckedError.dartCore(
  ///   value: -1,
  ///   info: .outOfIndex,
  ///   name: 'index',
  ///   start: 0,
  ///   end: 5,
  ///   length: 5,
  /// );
  /// ```
  factory dartCore({
    required T value,
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) => info._create(
    value,
    stackTrace: stackTrace,
    locale: locale,
    cause: cause,
    name: name,
    start: start,
    end: end,
    length: length,
  );

  /// Returns the formatted string representation with the `'Error'` suffix.
  @override
  String toString() => createMessage(errorPrefix: 'Error');

  @override
  Map<String, Object?> toMap() => {
    'kind': 'Error',
    ...super.toMap(),
    'stackTrace': ?stackTrace?.toString(),
  };
}

/// The default concrete implementation of [UncheckedError].
final class const GenericUncheckedError<T>({
  required super.value,
  required super.prefix,
  super.message,
  super.stackTrace,
  super.cause,
}) extends UncheckedError<T> {
  /// Creates a [GenericUncheckedError] mapped to a `dart:core` [Error].
  factory dartCore({
    required T value,
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) => info._create(
    value,
    stackTrace: stackTrace,
    locale: locale,
    cause: cause,
    name: name,
    start: start,
    end: end,
    length: length,
  );
}

/// Predefined `dart:core` [Error] templates with standard prefixes and
/// default English messages.
enum const DartErrorMessage({
  required final String prefix,
  required final String message,
}) {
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
  ),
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
      .argument => _ArgumentError<T>(
        value: value,
        prefix: prefix,
        message: ErrorMessage(message, locale: locale),
        stackTrace: stackTrace,
        cause: cause,
        name: name,
      ),
      .outOfRange || .outOfIndex => _OutOfError<T>(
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

final class const _ArgumentError<T>({
  required super.value,
  required super.prefix,
  super.message,
  super.stackTrace,
  super.cause,
  final String? name,
}) extends GenericUncheckedError<T> {
  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    return name != null ? '$base (Argument: $name)' : base;
  }

  @override
  Map<String, Object?> toMap() => {...super.toMap(), 'name': ?name};
}

final class const _OutOfError<T>({
  required super.value,
  required super.prefix,
  super.message,
  super.stackTrace,
  super.cause,
  final String? name,
  final dynamic start,
  final dynamic end,
  final int? length,
}) extends GenericUncheckedError<T> {
  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    final String info = {
      'name': ?name,
      'start': ?start,
      'end': ?end,
      'length': ?length,
    }.entries.map((e) => '${e.key}: ${e.value}').join(', ');

    return info.isNotEmpty ? '$base (Range: $info)' : base;
  }

  @override
  Map<String, Object?> toMap() => {
    ...super.toMap(),
    'name': ?name,
    'start': ?start,
    'end': ?end,
    'length': ?length,
  };
}
