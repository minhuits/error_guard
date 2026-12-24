import 'package:dio/dio.dart';
import 'package:error_guard/error_guard.dart';

ErrorMessage _resolveDioMessage(
  DioException error,
  ErrorMessage? errorMessage,
  Messages? message,
) {
  if (errorMessage != null) return errorMessage;
  if (message != null) return ErrorMessage.fromRecord(message);
  return ErrorMessage(_defaultEnglishFor(error));
}

String _defaultEnglishFor(DioException error) => switch (error.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out.',
      DioExceptionType.sendTimeout => 'Request send timed out.',
      DioExceptionType.receiveTimeout => 'Response receive timed out.',
      DioExceptionType.badCertificate => 'Invalid SSL/TLS certificate.',
      DioExceptionType.badResponse =>
        'Server responded with status code ${error.response?.statusCode ?? 'unknown'}.',
      DioExceptionType.cancel => 'HTTP request was cancelled.',
      DioExceptionType.connectionError => 'Network connection error occurred.',
      _ => error.message ?? 'An unexpected HTTP error occurred.',
    };

/// A strongly typed [CustomCheckedException] wrapping a [DioException] with
/// structured HTTP request and response metadata.
final class DioGuardException extends CustomCheckedException<DioException> {
  /// The category of the underlying [DioException].
  final DioExceptionType type;

  /// The HTTP status code returned by the server, if a response was received.
  final int? statusCode;

  /// The HTTP method of the failed request (e.g., `'GET'`, `'POST'`).
  final String method;

  /// The target [Uri] of the failed request.
  final Uri uri;

  /// The raw response body returned by the server, if available.
  final Object? responseData;

  /// Creates a [DioGuardException].
  const DioGuardException({
    required super.value,
    required this.type,
    required this.method,
    required this.uri,
    this.statusCode,
    this.responseData,
    super.prefix = 'Dio',
    super.message,
    super.cause,
  });

  /// Creates a [DioGuardException] from a [DioException].
  ///
  /// Automatically populates [type], [method], [uri], [statusCode],
  /// [responseData], and `cause`, and supplies a descriptive default English
  /// message when [errorMessage] is omitted.
  factory DioGuardException.fromDio(
    DioException error, {
    String prefix = 'Dio',
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) =>
      DioGuardException(
        value: error,
        type: error.type,
        method: error.requestOptions.method,
        uri: error.requestOptions.uri,
        statusCode: error.response?.statusCode,
        responseData: error.response?.data,
        prefix: prefix,
        message: _resolveDioMessage(error, errorMessage, message),
        cause: error,
      );

  @override
  String createMessage({required String errorPrefix}) {
    final String base = super.createMessage(errorPrefix: errorPrefix);
    final String statusPart = statusCode != null ? ' [$statusCode]' : '';
    return '$base ($method $uri$statusPart, type: ${type.name})';
  }

  @override
  Map<String, Object?> toMap() => {
        ...super.toMap(),
        'dioType': type.name,
        'method': method,
        'uri': uri.toString(),
        if (statusCode != null) 'statusCode': statusCode,
        if (responseData != null) 'responseData': responseData,
      };
}

/// Conversion extension from [DioException] to [DioGuardException].
extension DioExceptionGuardX on DioException {
  /// Converts this [DioException] into a structured [DioGuardException].
  DioGuardException toGuardException({
    String prefix = 'Dio',
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) =>
      DioGuardException.fromDio(
        this,
        prefix: prefix,
        errorMessage: _resolveDioMessage(this, errorMessage, message),
      );
}

/// Async guard extensions for [Future]s returning a Dio [Response].
extension DioFutureGuardX<T extends Object> on Future<Response<T>> {
  /// Awaits this Dio request and converts any [DioException] into a
  /// [DioGuardException].
  ///
  /// Programmer defects ([Error] / [UncheckedError]) are not caught and
  /// propagate uncaught.
  Future<Response<T>> guardDio({
    String prefix = 'Dio',
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) async {
    try {
      return await this;
    } on DioException catch (e) {
      throw DioGuardException.fromDio(
        e,
        prefix: prefix,
        errorMessage: _resolveDioMessage(e, errorMessage, message),
      );
    }
  }

  /// Awaits this Dio request, converts any [DioException] into a
  /// [DioGuardException], and validates that `response.data` is non-null,
  /// promoting it to non-nullable [T].
  Future<T> guardDioData({
    String prefix = 'Dio',
    ErrorMessage? errorMessage,
    @Deprecated('Use errorMessage instead.') Messages? message,
  }) async {
    final Response<T> response = await guardDio(
      prefix: prefix,
      errorMessage: errorMessage,
      // ignore: deprecated_member_use_from_same_package
      message: message,
    );
    return response.data.throwCheckedIfNull(
      prefix: prefix,
      errorMessage: errorMessage ??
          (message != null
              ? ErrorMessage.fromRecord(message)
              : const ErrorMessage('Response body was null.')),
    );
  }
}

/// Callback invoked when [ErrorGuardDioInterceptor] intercepts a [DioException].
typedef DioGuardExceptionHandler = void Function(DioGuardException exception);

/// A Dio [Interceptor] that converts intercepted [DioException]s into
/// [DioGuardException]s for centralized logging or monitoring without altering
/// Dio's interceptor chain.
final class ErrorGuardDioInterceptor extends Interceptor {
  /// The prefix used when constructing [DioGuardException].
  final String prefix;

  /// Optional callback invoked with the structured [DioGuardException].
  final DioGuardExceptionHandler? onGuardException;

  /// Creates an [ErrorGuardDioInterceptor].
  ErrorGuardDioInterceptor({this.prefix = 'Dio', this.onGuardException});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final DioGuardException guarded = err.toGuardException(prefix: prefix);
    onGuardException?.call(guarded);
    handler.next(err);
  }
}
