# `error_guard_dio` Reference

Use `error_guard_dio` (`^1.0.1`) with `dio: ^5.0.0`.

## 1. Guarding Requests & Promoting `response.data`

- `guardDio()` awaits `Future<Response<T>>` and converts `DioException` into
  `DioGuardException` (`CustomCheckedException<DioException>`).
- `guardDioData()` additionally validates `response.data` is non-null and
  promotes `T?` to non-nullable `T`.

```dart
import 'package:dio/dio.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_dio/error_guard_dio.dart';

Future<Map<String, dynamic>> fetchUser(Dio dio, String id) => dio
    .get<Map<String, dynamic>>('https://api.example.com/users/$id')
    .guardDioData(
      prefix: 'UsersApi',
      errorMessage: const ErrorMessage('Failed to load user profile.'),
    );
```

## 2. Structured HTTP Metadata on `DioGuardException`

`DioGuardException` automatically captures:
- `type` (`DioExceptionType`), `statusCode`, `method`, `uri`, `responseData`,
  and `cause` (the original `DioException`).
- `toMap()` exports `dioType`, `method`, `uri`, `statusCode`, `responseData`,
  and `cause` for structured logging.
- If `errorMessage` is omitted, a default English description is generated from
  `DioExceptionType`.

## 3. Centralized Monitoring via `ErrorGuardDioInterceptor`

Attach `ErrorGuardDioInterceptor` to observe all HTTP failures as
`DioGuardException` without disrupting Dio's error interceptor chain:

```dart
final dio = Dio()
  ..interceptors.add(
    ErrorGuardDioInterceptor(
      prefix: 'Http',
      onGuardException: (DioGuardException ex) {
        logger.warning(ex.toString(), ex.toMap());
      },
    ),
  );
```

## 4. Direct Conversion

Inside a `catch` block, convert any `DioException` with
`e.toGuardException(prefix: 'Api')`.
