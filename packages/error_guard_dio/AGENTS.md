# AGENTS.md (`error_guard_dio`)

Package-specific instructions for `packages/error_guard_dio`. See root [`../../AGENTS.md`](../../AGENTS.md) for monorepo-wide rules.

## Scope & Invariants

- **Dependencies**: Pure Dart only (`dio: ^5.4.0`, `error_guard: ^1.2.1`, `sdk: ^3.6.0`). Do **not** depend on `flutter`.
- **Cross-Version `DioExceptionType` Safety**:
  - Newer `dio` 5.x minors occasionally add enum members (e.g., `transformTimeout` in `dio 5.11+`). Always include a wildcard `_ =>` arm when switching on `DioExceptionType` so the package compiles across all `dio: ^5.0.0` versions.
- **Structured HTTP Context**:
  - `DioGuardException` MUST extend `CustomCheckedException<DioException>`, preserve `cause: error`, and expose `type`, `statusCode`, `method`, `uri`, `responseData` in both properties and `toMap()`.
- **Non-Destructive Interceptor**:
  - `ErrorGuardDioInterceptor.onError` MUST call `handler.next(err)` after invoking `onGuardException` so existing Dio interceptor chains are never broken.
- **Checked vs Unchecked Boundary**:
  - `guardDio()` and `guardDioData()` catch **only** `DioException` (never swallow `Error` / `UncheckedError`).
- **File Layout**: Single-file library (`lib/error_guard_dio.dart`) — do **not** introduce a `lib/src/` folder unless the package grows to 3+ implementation files.
- **Tests**: Use an in-memory `HttpClientAdapter` stub; never make real network calls in unit tests.

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
