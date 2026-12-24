# Changelog

## [1.0.1] - 2026-12-24

### Changed

* **Internal Deduplication & Layout**: Delegated message resolution to `ErrorMessage.resolve` (`error_guard: ^1.2.1`) and flattened to a single-file library (`lib/error_guard_dio.dart`) without a `src/` folder.

## [1.0.0] - 2026-12-24

### Added

* **`DioGuardException`**: `CustomCheckedException<DioException>` subclass capturing `type`, `statusCode`, `method`, `uri`, `responseData`, default English messages per `DioExceptionType`, and structured `toMap()`.
* **`DioExceptionGuardX`**: Added `toGuardException()` conversion on `DioException`.
* **`DioFutureGuardX`**: Added `guardDio()` and `guardDioData()` (with non-null `T` type promotion) on `Future<Response<T>>`.
* **`ErrorGuardDioInterceptor`**: Added Dio `Interceptor` for centralized `DioGuardException` observation.
