part of 'guard_base.dart';

/// An unexpected error caused by programmer mistakes or broken invariants.
///
/// Following Dart's [Error] philosophy, an [UncheckedError] represents a
/// defect that should be fixed in code rather than caught and recovered from.
/// Always captures or preserves a [stackTrace] when available.
sealed class UncheckedError<T> extends BaseException<T> implements Error {
  /// The call stack at the point where the error was created or thrown.
  @override
  final StackTrace? stackTrace;

  /// Creates an [UncheckedError].
  const UncheckedError({
    required super.value,
    required super.prefix,
    super.message = const ErrorMessage.empty(),
    this.stackTrace,
    super.cause,
  });

  /// Creates a [GenericUncheckedError] with a custom [prefix] and
  /// [errorMessage].
  ///
  /// The legacy [message] record parameter is still accepted for backwards
  /// compatibility and automatically converted to an [ErrorMessage].
  factory UncheckedError.create({
    required T value,
    required String prefix,
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
    StackTrace? stackTrace,
    Object? cause,
  }) =>
      GenericUncheckedError<T>(
        value: value,
        prefix: prefix,
        message: _resolveErrorMessage(errorMessage, message),
        stackTrace: stackTrace,
        cause: cause,
      );

  /// Creates an [UncheckedError] mapped to a standard `dart:core` [Error].
  ///
  /// On Dart 3.10+, callers can use dot shorthands for [info]
  /// (e.g. `info: .outOfIndex`).
  factory UncheckedError.dartCore({
    required T value,
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) =>
      info._create(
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
        if (stackTrace != null) 'stackTrace': stackTrace.toString(),
      };
}

/// The default concrete implementation of [UncheckedError].
final class GenericUncheckedError<T> extends UncheckedError<T> {
  /// Creates a [GenericUncheckedError].
  const GenericUncheckedError({
    required super.value,
    required super.prefix,
    super.message,
    super.stackTrace,
    super.cause,
  });

  /// Creates a [GenericUncheckedError] mapped to a `dart:core` [Error].
  factory GenericUncheckedError.dartCore({
    required T value,
    required DartErrorMessage info,
    StackTrace? stackTrace,
    String? locale,
    Object? cause,
    String? name,
    dynamic start,
    dynamic end,
    int? length,
  }) =>
      info._create(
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

/// Extension point for defining custom [UncheckedError] subclasses.
///
/// Extends [UncheckedError] as an `abstract base class` so applications can
/// define custom invariant or system error types while preserving
/// [UncheckedError] exhaustiveness (`GenericUncheckedError` vs
/// [CustomUncheckedError]) and [BaseException] formatting invariants.
abstract base class CustomUncheckedError<T> extends UncheckedError<T> {
  /// Creates a [CustomUncheckedError].
  const CustomUncheckedError({
    required super.value,
    required super.prefix,
    super.message,
    super.stackTrace,
    super.cause,
  });
}

final class _ArgumentError<T> extends GenericUncheckedError<T> {
  final String? name;

  const _ArgumentError({
    required super.value,
    required super.prefix,
    super.message,
    super.stackTrace,
    super.cause,
    this.name,
  });

  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    return name != null ? '$base (Argument: $name)' : base;
  }

  @override
  Map<String, Object?> toMap() => {
        ...super.toMap(),
        if (name != null) 'name': name,
      };
}

final class _OutOfError<T> extends GenericUncheckedError<T> {
  final String? name;
  final dynamic start;
  final dynamic end;
  final int? length;

  const _OutOfError({
    required super.value,
    required super.prefix,
    super.message,
    super.stackTrace,
    super.cause,
    this.name,
    this.start,
    this.end,
    this.length,
  });

  Map<String, Object> get _rangeFields => {
        if (name != null) 'name': name!,
        if (start != null) 'start': start as Object,
        if (end != null) 'end': end as Object,
        if (length != null) 'length': length!,
      };

  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    final String info =
        _rangeFields.entries.map((e) => '${e.key}: ${e.value}').join(', ');

    return info.isNotEmpty ? '$base (Range: $info)' : base;
  }

  @override
  Map<String, Object?> toMap() => {...super.toMap(), ..._rangeFields};
}
