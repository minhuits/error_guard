part 'error_checked_exception.dart';
part 'error_unchecked.dart';
part 'extension.dart';
part 'future_extension.dart';

ErrorMessage _resolveErrorMessage(
  ErrorMessage? errorMessage,
  Messages? message,
) => errorMessage ?? (message != null ? .fromRecord(message) : const .empty());

/// Legacy structured multi-language error message record from `v1.x`.
///
/// Convert existing [Messages] records to [ErrorMessage] via
/// [ErrorMessage.fromRecord] or [MessagesX.toErrorMessage].
typedef Messages = ({String english, String? locale});

/// Migration and null-safe helpers for legacy [Messages] records.
extension MessagesX on Messages {
  /// Converts this legacy [Messages] record into an [ErrorMessage].
  ErrorMessage get toErrorMessage => ErrorMessage.fromRecord(this);

  /// The trimmed [locale] message, or `null` when [locale] is `null`, empty,
  /// or whitespace-only.
  String? get normalizedLocale => toErrorMessage.normalizedLocale;

  /// Whether a non-empty [locale] message is present.
  bool get hasLocale => toErrorMessage.hasLocale;

  /// The normalized [locale] message when available; otherwise [english].
  String get localizedOrEnglish => toErrorMessage.localizedOrEnglish;

  /// Whether both [english] and [normalizedLocale] are empty.
  bool get isEmpty => toErrorMessage.isEmpty;
}

/// An immutable, null-safe multi-language error message.
///
/// Provides a required [english] description for system logging and an
/// optional [locale] description for localized user-facing output.
///
/// Supports Dart 3.10+ dot shorthands:
/// ```dart
/// user.throwCheckedIfNull(
///   prefix: 'User',
///   message: .new('User profile not found.'),
/// );
/// ```
final class const ErrorMessage(final String english, {final String? locale}) {
  /// Creates an empty [ErrorMessage].
  const new empty() : this('');

  /// Creates an [ErrorMessage] from a legacy [Messages] record.
  new fromRecord(Messages record) : this(record.english, locale: record.locale);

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

  /// Converts this [ErrorMessage] back into a legacy [Messages] record.
  Messages toRecord() => (english: english, locale: locale);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ErrorMessage &&
          english == other.english &&
          normalizedLocale == other.normalizedLocale;

  @override
  int get hashCode => Object.hash(english, normalizedLocale);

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
abstract final class const BaseException<T>({
  required final T value,
  required final String prefix,
  required final ErrorMessage message,
  final Object? cause,
}) {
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
    'message': {'english': message.english, 'locale': message.normalizedLocale},
    'cause': ?cause?.toString(),
  };
}
