part of 'error_base_exception.dart';

/// A predictable failure occurring due to external factors or business rules.
///
/// Represents recoverable business logic exceptions (such as validation errors,
/// API failures, or missing permissions) that callers should explicitly handle
/// via `try-catch` or functional types like `Either` / `TaskEither`.
sealed class const CheckedException<T>({
  required super.value,
  required super.prefix,
  super.message = const .empty(),
  super.cause,
}) extends BaseException<T> implements Exception {
  /// Creates a [GenericCheckedException] with a custom [prefix] and
  /// [errorMessage].
  ///
  /// The legacy [message] record parameter is still accepted for backwards
  /// compatibility and automatically converted to an [ErrorMessage].
  factory create({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) => GenericCheckedException<T>(
    value: value,
    prefix: prefix,
    message: _resolveErrorMessage(errorMessage, message),
    cause: cause,
  );

  /// Creates a [CheckedException] mapped to a standard `dart:core` exception.
  ///
  /// Supports Dart 3.10+ dot shorthands for [info]:
  /// ```dart
  /// final ex = CheckedException.dartCore(
  ///   value: 'abc',
  ///   info: .format,
  ///   offset: 0,
  /// );
  /// ```
  factory dartCore({
    required T value,
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) => info._create(value, locale: locale, cause: cause, offset: offset);

  /// Returns the formatted string representation with the `'Exception'` suffix.
  @override
  String toString() => createMessage(errorPrefix: 'Exception');

  @override
  Map<String, Object?> toMap() => {'kind': 'Exception', ...super.toMap()};
}

/// The default concrete implementation of [CheckedException].
final class const GenericCheckedException<T>({
  required super.value,
  required super.prefix,
  super.message,
  super.cause,
}) extends CheckedException<T> {
  /// Creates a [GenericCheckedException] mapped to a `dart:core` exception.
  factory dartCore({
    required T value,
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) => info._create(value, locale: locale, cause: cause, offset: offset);
}

/// Predefined `dart:core` [Exception] templates with standard prefixes and
/// default English messages.
enum const DartExceptionMessage({
  required final String prefix,
  required final String message,
}) {
  /// Corresponds to [FormatException].
  format(
    prefix: 'Format',
    message: 'The provided value does not match the expected format.',
  ),
}

extension _DartExceptionMessageX on DartExceptionMessage {
  GenericCheckedException<T> _create<T>(
    T value, {
    int? offset,
    String? locale,
    Object? cause,
  }) {
    return switch (this) {
      .format => _FormatException<T>(
        value: value,
        prefix: prefix,
        message: ErrorMessage(message, locale: locale),
        cause: cause,
        offset: offset,
      ),
    };
  }
}

final class const _FormatException<T>({
  required super.value,
  required super.prefix,
  super.message,
  super.cause,
  final int? offset,
}) extends GenericCheckedException<T> {
  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    return offset != null ? '$base (at offset $offset)' : base;
  }

  @override
  Map<String, Object?> toMap() => {...super.toMap(), 'offset': ?offset};
}
