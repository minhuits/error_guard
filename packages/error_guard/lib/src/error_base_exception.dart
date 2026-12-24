part 'error_checked_exception.dart';
part 'error_unchecked.dart';
part 'extension.dart';
part 'future_extension.dart';

ErrorMessage _resolveErrorMessage(
  ErrorMessage? errorMessage,
  Messages? message,
) =>
    ErrorMessage.resolve(errorMessage, legacyMessage: message);

/// Legacy structured multi-language error message record from `v1.x`.
///
/// Convert existing [Messages] records to [ErrorMessage] via
/// [ErrorMessage.fromRecord] or [MessagesX.toErrorMessage].
typedef Messages = ({String english, String? locale});

/// Migration and null-safe helpers for legacy [Messages] records.
extension MessagesX on Messages {
  /// The trimmed [locale] message, or `null` when [locale] is `null`, empty,
  /// or whitespace-only.
  String? get normalizedLocale {
    final String? trimmed = locale?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  /// Whether a non-empty [locale] message is present.
  bool get hasLocale => normalizedLocale != null;

  /// The normalized [locale] message when available; otherwise [english].
  String get localizedOrEnglish => normalizedLocale ?? english;

  /// Whether both [english] and [normalizedLocale] are empty.
  bool get isEmpty => english.isEmpty && !hasLocale;

  /// Converts this legacy [Messages] record into an [ErrorMessage].
  ErrorMessage toErrorMessage() => ErrorMessage.fromRecord(this);
}

/// An immutable, null-safe multi-language error message.
///
/// Provides a required [english] description for system logging and an
/// optional [locale] payload for localized user-facing output—supporting either
/// a plain [String], an `enum` error code, or an i18n key object.
///
/// On Dart 3.10+, callers can use dot shorthands (e.g. `errorMessage: .new('...')`).
final class ErrorMessage {
  /// The English description message for system logging.
  final String english;

  /// The optional localized message, error code enum, or i18n key object.
  final Object? locale;

  /// Creates an [ErrorMessage] with a required [english] description and an
  /// optional [locale] payload.
  const ErrorMessage(this.english, {this.locale});

  /// Creates an empty [ErrorMessage].
  const ErrorMessage.empty() : this('');

  /// Creates an [ErrorMessage] from a legacy [Messages] record.
  ErrorMessage.fromRecord(Messages record)
      : this(record.english, locale: record.locale);

  /// Resolves an [ErrorMessage] from an optional [errorMessage], falling back
  /// to a legacy [legacyMessage] record, and finally to [fallback].
  static ErrorMessage resolve(
    ErrorMessage? errorMessage, {
    Messages? legacyMessage,
    ErrorMessage fallback = const ErrorMessage.empty(),
  }) =>
      errorMessage ??
      (legacyMessage != null
          ? ErrorMessage.fromRecord(legacyMessage)
          : fallback);

  Object? get _canonicalLocale => switch (locale) {
        final String s when s.trim().isEmpty => null,
        final String s => s.trim(),
        final Object? other => other,
      };

  /// The normalized string representation of [locale], or `null` when [locale]
  /// is `null`, empty, or a whitespace-only [String].
  ///
  /// Non-[String] objects (such as enum error codes or i18n keys) are
  /// converted via [Object.toString].
  String? get normalizedLocale => _canonicalLocale?.toString();

  /// Whether a non-empty [locale] payload is present.
  bool get hasLocale => normalizedLocale != null;

  /// The normalized [locale] string when available; otherwise [english].
  String get localizedOrEnglish => normalizedLocale ?? english;

  /// Whether both [english] and [normalizedLocale] are empty.
  bool get isEmpty => english.isEmpty && !hasLocale;

  /// Converts this [ErrorMessage] back into a legacy [Messages] record.
  Messages toRecord() => (english: english, locale: normalizedLocale);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ErrorMessage &&
          english == other.english &&
          _canonicalLocale == other._canonicalLocale;

  @override
  int get hashCode => Object.hash(english, _canonicalLocale);

  @override
  String toString() => localizedOrEnglish;
}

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

    final bool hasEnglish = message.english.isNotEmpty;
    final String? normalizedLocale = message.normalizedLocale;
    final bool hasLocale = normalizedLocale != null;

    if (message.isEmpty && cause == null) {
      return '$prefix: Failed to parse $value $typeInfo';
    }

    final List<String> bodyParts = [
      if (hasEnglish) '[English] ${message.english}',
      if (hasLocale) '[Locale] $normalizedLocale',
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
