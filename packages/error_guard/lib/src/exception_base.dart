part 'exception_checked.dart';
part 'exception_future_extension.dart';
part 'exception_message.dart';
part 'exception_sync_extension.dart';
part 'exception_unchecked.dart';

/// The top-level abstract base class for all exceptions and errors in
/// `error_guard`.
///
/// Manages the raw [value] that caused the failure, an identification [prefix],
/// structured multi-language [message] descriptions, and an optional underlying
/// [cause] for exception chaining.
///
/// Cannot be instantiated directly; use [CheckedException] or [UncheckedError].
abstract final class BaseException<T> {
  /// The raw data that directly caused the exception or error.
  final T value;

  /// The name prefix representing the category of the failure.
  final String prefix;

  /// Detailed description messages for logging or user-facing display.
  final ErrorMessage message;

  /// The optional underlying error or exception that caused this failure.
  final Object? cause;

  /// Creates a [BaseException].
  const BaseException({
    required this.value,
    required this.prefix,
    required this.message,
    this.cause,
  });

  /// Generates a formatted error message string.
  ///
  /// Uses [errorPrefix] (such as `'Exception'` or `'Error'`) to construct a
  /// structured log output containing type tracking information, localized
  /// messages, and [cause] when present.
  String createMessage({required String errorPrefix}) {
    final String typeInfo = value.runtimeType.toString() == T.toString()
        ? '($T)'
        : '(${value.runtimeType} as $T)';

    if (message.isEmpty && cause == null) {
      return '$prefix: Failed to parse $value $typeInfo';
    }

    final String? locale = message.normalizedLocale;
    final List<String> bodyParts = [
      if (message.english.isNotEmpty) '[English] ${message.english}',
      if (locale != null) '[Locale] $locale',
      if (cause != null) '[Cause] $cause',
    ];

    return '$prefix$errorPrefix: value = $value $typeInfo\n${bodyParts.join('\n')}';
  }

  /// Converts this exception or error into a structured map for logging tools.
  ///
  /// Suitable for serialization to external monitoring services such as Sentry,
  /// Crashlytics, or structured JSON loggers.
  Map<String, Object?> toMap() => {
        'prefix': prefix,
        'value': value,
        'expectedType': '$T',
        'runtimeType': '${value.runtimeType}',
        'message': {
          'english': message.english,
          'locale': message.normalizedLocale,
        },
        if (cause != null) 'cause': cause.toString(),
      };
}
