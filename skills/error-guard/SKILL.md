---
name: error-guard
description: >-
  Guides Dart and Flutter applications using the error_guard package suite
  (error_guard, error_guard_bloc, error_guard_dio, error_guard_fpdart,
  error_guard_riverpod). Use when implementing structured error handling,
  separating CheckedException from UncheckedError, promoting nullable values
  without `!`, defining CustomCheckedException/CustomUncheckedError domain
  types, or integrating error_guard with Dio, Bloc, Riverpod, or fpdart.
---

# Using `error_guard`

`error_guard` enforces a clear boundary between **predictable business failures**
(`CheckedException`) and **programmer/system defects** (`UncheckedError`) while
preserving Dart's null-safety type promotion and zero-dependency core.

## 1. Choosing Packages

Install only the companion packages that match the project's stack:

| Stack | Package | Reference |
| :--- | :--- | :--- |
| Core (required, 0 dependencies) | `error_guard: ^1.2.3` | This file |
| HTTP (`dio`) | `error_guard_dio: ^1.0.1` | [Dio Guide](./references/dio.md) |
| Functional (`fpdart`) | `error_guard_fpdart: ^1.0.1` | [fpdart Guide](./references/fpdart.md) |
| State (`bloc` / `flutter_bloc`) | `error_guard_bloc: ^1.0.1` | [Bloc Guide](./references/bloc.md) |
| State (`riverpod` / `flutter_riverpod`) | `error_guard_riverpod: ^1.0.1` | [Riverpod Guide](./references/riverpod.md) |

Read only the reference files that correspond to packages actually present in
the target project's `pubspec.yaml`.

## 2. Decision Tree: `CheckedException` vs `UncheckedError`

- Use **`CheckedException`** (`implements Exception`) for **predictable,
  recoverable failures**: invalid user input, missing API fields, HTTP 4xx/5xx,
  auth/permission failures, business rule violations.
- Use **`UncheckedError`** (`implements Error`) for **programmer mistakes or
  broken invariants**: missing required DI/env config, impossible state
  transitions, out-of-range internal indices. `UncheckedError` captures
  `StackTrace` automatically and should be fixed in code, not swallowed.

## 3. Core Patterns

### Null Check & Type Promotion (Avoid `!`)
```dart
// Sync (T? -> T)
final User currentUser = user.throwCheckedIfNull(
  prefix: 'User',
  errorMessage: const ErrorMessage('User profile not found.'),
);

// Async (Future<T?> -> Future<T>)
final User activeUser = await fetchUser().throwCheckedIfOrNull(
  (u) => !u.isActive,
  prefix: 'Auth',
  errorMessage: const ErrorMessage('Active user not found.'),
);
```
*(On Dart `3.10+`, shorten `const ErrorMessage(...)` to `.new(...)` and
`DartExceptionMessage.format` to `.format`.)*

### Conditional Validation & `dart:core` Templates
```dart
age.throwCheckedIf(
  (v) => v < 19,
  prefix: 'Auth',
  errorMessage: const ErrorMessage(
    'Adult certification required.',
    locale: '성인 인증이 필요합니다.',
  ),
);

final ex = CheckedException.dartCore(
  value: raw,
  info: DartExceptionMessage.format,
  offset: 0,
);
```

### Flexible `ErrorMessage.locale` (`Object?`)
`ErrorMessage.locale` accepts either a localized `String` OR a typed `enum` /
i18n key object for UI-layer translation (`intl` / `slang` / ARB):
```dart
enum AuthErrorCode { tokenExpired }

const msg = ErrorMessage(
  'Session token expired.',
  locale: AuthErrorCode.tokenExpired,
);
// UI layer switches on `ex.message.locale`; logs/Sentry use `ex.toMap()`.
```

### Custom Domain Subclasses & PII Redaction
Extend `CustomCheckedException<T>` or `CustomUncheckedError<T>` when domain
code needs strongly typed exceptions, extra metadata, or sensitive-value
redaction while keeping `CheckedException`/`UncheckedError` `sealed`
exhaustiveness:
```dart
final class AuthException extends CustomCheckedException<String> {
  final int statusCode;

  const AuthException({
    required super.value,
    required this.statusCode,
    super.message,
    super.cause,
  }) : super(prefix: 'Auth');

  @override
  String createMessage({required String errorPrefix}) =>
      '$prefix$errorPrefix: [REDACTED] (status: $statusCode)';

  @override
  Map<String, Object?> toMap() => {
    ...super.toMap(),
    'value': '[REDACTED]',
    'statusCode': statusCode,
  };
}
```

### Exception Chaining & Structured Logging
Pass `cause: originalError` when wrapping external exceptions, and send
`exception.toMap()` directly to Sentry, Crashlytics, or structured JSON loggers.

## 4. Anti-Patterns to Avoid

1. **Do not use deprecated `message:`**: Always pass `errorMessage:` (the legacy
   `message:` record parameter is `@Deprecated`).
2. **Do not swallow `Error` / `UncheckedError`**: Never convert `Error` or
   `UncheckedError` into user-facing `CheckedException` or `Left` failures.
3. **Do not log raw secrets**: Override `createMessage` and `toMap` in a
   `CustomCheckedException` subclass if `value` can contain tokens, passwords,
   or PII.
4. **Do not use `!` after manual null checks**: Prefer `throwCheckedIfNull` /
   `throwUncheckedIfNull` for concise, tracked type promotion.
