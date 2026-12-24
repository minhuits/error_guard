part of 'error_base_exception.dart';

/// A predictable failure occurring due to external factors or business rules.
///
/// Represents recoverable business logic exceptions (such as validation errors,
/// API failures, or missing permissions) that callers should explicitly handle
/// via `try-catch` or functional types like `Either` / `TaskEither`.
sealed class CheckedException<T> extends BaseException<T> implements Exception {
  /// Creates a [CheckedException].
  const CheckedException({
    required super.value,
    required super.prefix,
    super.message = const ErrorMessage.empty(),
    super.cause,
  });

  /// Creates a [GenericCheckedException] with a custom [prefix] and
  /// [errorMessage].
  ///
  /// The legacy [message] record parameter is still accepted for backwards
  /// compatibility and automatically converted to an [ErrorMessage].
  factory CheckedException.create({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    Object? cause,
  }) =>
      GenericCheckedException<T>(
        value: value,
        prefix: prefix,
        message: _resolveErrorMessage(errorMessage, message),
        cause: cause,
      );

  /// Creates a [CheckedException] mapped to a standard `dart:core` exception.
  ///
  /// On Dart 3.10+, callers can use dot shorthands for [info] (e.g. `info: .format`).
  factory CheckedException.dartCore({
    required T value,
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) =>
      info._create(value, locale: locale, cause: cause, offset: offset);

  /// Returns the formatted string representation with the `'Exception'` suffix.
  @override
  String toString() => createMessage(errorPrefix: 'Exception');

  @override
  Map<String, Object?> toMap() => {'kind': 'Exception', ...super.toMap()};
}

/// The default concrete implementation of [CheckedException].
final class GenericCheckedException<T> extends CheckedException<T> {
  /// Creates a [GenericCheckedException].
  const GenericCheckedException({
    required super.value,
    required super.prefix,
    super.message,
    super.cause,
  });

  /// Creates a [GenericCheckedException] mapped to a `dart:core` exception.
  factory GenericCheckedException.dartCore({
    required T value,
    required DartExceptionMessage info,
    String? locale,
    Object? cause,
    int? offset,
  }) =>
      info._create(value, locale: locale, cause: cause, offset: offset);
}

/// Extension point for defining custom domain [CheckedException] subclasses.
///
/// Extends [CheckedException] as an `abstract base class` so applications can
/// define strongly typed domain exceptions while preserving [CheckedException]
/// exhaustiveness (`GenericCheckedException` vs [CustomCheckedException]) and
/// [BaseException] formatting invariants.
abstract base class CustomCheckedException<T> extends CheckedException<T> {
  /// Creates a [CustomCheckedException].
  const CustomCheckedException({
    required super.value,
    required super.prefix,
    super.message,
    super.cause,
  });
}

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

final class _FormatException<T> extends GenericCheckedException<T> {
  final int? offset;

  const _FormatException({
    required super.value,
    required super.prefix,
    super.message,
    super.cause,
    this.offset,
  });

  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    return offset != null ? '$base (at offset $offset)' : base;
  }

  @override
  Map<String, Object?> toMap() => {
        ...super.toMap(),
        if (offset != null) 'offset': offset,
      };
}
