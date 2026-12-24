# error_guard_dio 🛡️

Official [`dio`](https://pub.dev/packages/dio) companion package for [`error_guard`](https://pub.dev/packages/error_guard).

Converts `DioException` into structured `DioGuardException` (`CustomCheckedException<DioException>`) with HTTP metadata (`statusCode`, `method`, `uri`, `dioType`, `responseData`), type-promoted response data guards, and an error-routing `Interceptor`—while keeping `error_guard` zero-dependency.

---

## 🌟 Key Features

* **`DioGuardException`**: Extends `CustomCheckedException<DioException>` with `type`, `statusCode`, `method`, `uri`, `responseData`, automatic `cause` chaining, descriptive default messages per `DioExceptionType`, and structured `toMap()`.
* **`DioFutureGuardX`**: `guardDio()` wraps `DioException` into `DioGuardException`, and `guardDioData()` additionally promotes `response.data` from `T?` to non-nullable `T`.
* **`ErrorGuardDioInterceptor`**: Centralizes HTTP error logging/monitoring via `onGuardException` without disrupting Dio's interceptor chain.
* **Pure Dart**: Works in Dart CLI, server, web, and Flutter apps (`sdk: ^3.6.0`).

---

## 🚀 Usage Examples

### 1. Request & Non-Null Data Promotion (`guardDio` / `guardDioData`)

```dart
import 'package:dio/dio.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_dio/error_guard_dio.dart';

Future<Map<String, dynamic>> fetchUser(Dio dio, String id) async {
  return dio
      .get<Map<String, dynamic>>('https://api.example.com/users/$id')
      .guardDioData(
        prefix: 'UsersApi',
        errorMessage: const ErrorMessage(
          'Failed to fetch user profile.',
          locale: '사용자 정보를 불러오지 못했습니다.',
        ),
      );
}
```

### 2. Centralized Monitoring (`ErrorGuardDioInterceptor`)

```dart
final dio = Dio()
  ..interceptors.add(
    ErrorGuardDioInterceptor(
      prefix: 'Http',
      onGuardException: (DioGuardException ex) {
        // Send structured HTTP context to Sentry / Crashlytics / logger
        print(ex.toMap());
      },
    ),
  );
```

### 3. Direct Conversion (`DioException.toGuardException`)

```dart
try {
  await dio.get<String>('https://api.example.com/health');
} on DioException catch (e) {
  throw e.toGuardException(prefix: 'HealthCheck');
}
```

---

## 📦 Installation

Requires Dart SDK `^3.6.0`.

```yaml
dependencies:
  dio: ^5.4.0
  error_guard: ^1.2.1
  error_guard_dio: ^1.0.2
```

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_dio/error_guard_dio.dart';
```
