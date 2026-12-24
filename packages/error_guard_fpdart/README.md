# error_guard_fpdart 🛡️

Official [`fpdart`](https://pub.dev/packages/fpdart) companion package for [`error_guard`](https://pub.dev/packages/error_guard).

Bridges `Either`, `TaskEither`, and `Option` with `CheckedException`, `CustomCheckedException`, and `UncheckedError` while keeping `error_guard` itself zero-dependency.

---

## 🌟 Key Features

* **Concise Type Aliases**: `GuardEither<T, R>`, `GuardTaskEither<T, R>`, `GuardResult<R>`, `GuardTask<R>`, `CustomGuardEither<E, R>`, `CustomGuardTaskEither<E, R>`, `CustomGuardResult<R>`, and `CustomGuardTask<R>`.
* **Value & Nullable Extensions**: `toEitherIf`, `toDartEitherIf`, `toTaskEitherIf`, `toLeftChecked`, `toEitherIfNull`, `toEitherIfOrNull`, `toTaskEitherIfNull`, and `toTaskEitherIfOrNull`.
* **Custom Domain Exception Support**: `CustomCheckedExceptionFpX` (`toLeft`, `toTaskLeft`) and `toCustomEitherIf*` / `toCustomTaskEitherIf*` / `toCustomGuardEither` preserving concrete `CustomCheckedException` types.
* **Pipeline Bridges**: `Option.toGuardEither`, `Either.guardIf`, `TaskEither.guardIf`, and `Future.toGuardTaskEither`.
* **Checked vs Unchecked Boundary (`FpErrorGuard`)**: Captures `CheckedException` and standard `Exception` into `Left`, while intentionally letting programmer bugs (`Error` / `UncheckedError`) propagate uncaught.

---

## 📘 Type Aliases

| Alias | Underlying Type | Use Case |
| :--- | :--- | :--- |
| `GuardEither<T, R>` | `Either<CheckedException<T>, R>` | Typed sync validation |
| `GuardTaskEither<T, R>` | `TaskEither<CheckedException<T>, R>` | Typed async validation |
| `GuardResult<R>` | `Either<CheckedException<Object?>, R>` | Multi-step `flatMap` sync pipelines |
| `GuardTask<R>` | `TaskEither<CheckedException<Object?>, R>` | Multi-step `flatMap` async pipelines |
| `CustomGuardEither<E, R>` | `Either<E, R>` | Concrete `CustomCheckedException` sync flows |
| `CustomGuardTaskEither<E, R>` | `TaskEither<E, R>` | Concrete `CustomCheckedException` async flows |
| `CustomGuardResult<R>` | `Either<CustomCheckedException<Object?>, R>` | Heterogeneous custom exception sync pipelines |
| `CustomGuardTask<R>` | `TaskEither<CustomCheckedException<Object?>, R>` | Heterogeneous custom exception async pipelines |

---

## 🚀 Usage Examples

### 1. Null Check & Type Promotion (`NullableFpGuardX`)

Validate nullable values and immediately promote `T?` to non-nullable `T` on the `Right` side.

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_fpdart/error_guard_fpdart.dart';

class UserProfile {
  final String name;
  const UserProfile(this.name);
}

GuardEither<String?, UserProfile> getUser(String? id) => id
    .toEitherIfNull(
      prefix: 'Storage',
      errorMessage: const ErrorMessage(
        'ID is required to fetch user.',
        locale: '사용자 조회를 위해 ID가 필요합니다.',
      ),
    )
    .map((validId) => UserProfile('User-$validId'));

GuardTaskEither<String?, String> updateNickname(String? newName) => newName
    .toTaskEitherIfOrNull(
      (v) => v.isEmpty,
      prefix: 'Validation',
      errorMessage: const ErrorMessage('Name cannot be empty.'),
    )
    .map((name) => 'Updated to $name');
```

*(On Dart 3.10+, you can shorten `const ErrorMessage(...)` to `.new(...)`.)*

---

### 2. Value & Dart Core Validation (`FpGuardX`)

Convert values directly into `Either` or `TaskEither` when a business rule or `dart:core` format check fails.

```dart
GuardEither<int, int> validateAdult(int age) => age.toEitherIf(
  (v) => v < 19,
  prefix: 'Auth',
  errorMessage: const ErrorMessage(
    'Adult certification required.',
    locale: '성인 인증이 필요합니다.',
  ),
);

GuardEither<String, String> validateNumericString(String raw) =>
    raw.toDartEitherIf(
      (v) => int.tryParse(v) == null,
      info: DartExceptionMessage.format,
      offset: 0,
    );
```

---

### 3. Checked vs Unchecked Boundary (`FpErrorGuard` & `FutureFpGuardX`)

Unlike raw `TaskEither.tryCatch` (which catches every `Object` and can hide programmer bugs), `FpErrorGuard` only converts `CheckedException` and standard `Exception` into `Left`, while allowing `Error` and `UncheckedError` to propagate.

```dart
// Synchronous execution guard
GuardResult<int> parsePort(String raw) => FpErrorGuard.run(
  () => int.parse(raw),
  prefix: 'Config',
  errorMessage: const ErrorMessage('Port must be a valid integer.'),
);

// Asynchronous execution guard
GuardTask<int> parseRemoteCount(Future<String> rawFuture) =>
    FpErrorGuard.runAsync(
      () async => int.parse(await rawFuture),
      prefix: 'Parsing',
      errorMessage: const ErrorMessage('Invalid count payload.'),
    );

// Direct Future conversion
GuardTask<String> fetchSafe(Future<String> request) => request.toGuardTaskEither(
  prefix: 'Network',
  errorMessage: const ErrorMessage('Network request failed.'),
);
```

---

### 4. `Option`, `Either`, and `TaskEither` Pipeline Bridges

Bridge `Option` into `GuardEither` or inject additional business checks mid-pipeline with `guardIf`.

```dart
import 'package:fpdart/fpdart.dart';

// Option -> GuardEither
GuardEither<Option<String>, String> requireCache(Option<String> cached) =>
    cached.toGuardEither(
      prefix: 'Cache',
      errorMessage: const ErrorMessage('Cache miss.'),
    );

// Mid-pipeline validation with guardIf
GuardTask<int> loadPositiveQuota(Future<int> quotaFuture) => quotaFuture
    .toGuardTaskEither(prefix: 'Quota')
    .guardIf(
      (quota) => quota <= 0,
      prefix: 'Quota',
      errorMessage: const ErrorMessage('Quota exhausted.'),
    );
```

---

### 5. Custom Domain Exceptions (`CustomCheckedException`)

Preserve concrete `CustomCheckedException` subclasses in your `Either` and `TaskEither` signatures for strongly typed domain error handling.

```dart
final class AuthException extends CustomCheckedException<String> {
  final int statusCode;

  const AuthException({
    required super.value,
    required this.statusCode,
    super.message,
  }) : super(prefix: 'Auth');
}

// Nullable validation returning CustomGuardEither<AuthException, String>
CustomGuardEither<AuthException, String> validateToken(String? token) =>
    token.toCustomEitherIfOrNull(
      (t) => t.trim().isEmpty,
      (raw) => AuthException(
        value: raw ?? 'null',
        statusCode: 401,
        message: const ErrorMessage('Missing or empty token.'),
      ),
    );

// Directly create Left / TaskEither.left from a CustomCheckedException
CustomGuardTaskEither<AuthException, String> rejectExpired() =>
    const AuthException(
      value: 'expired',
      statusCode: 401,
      message: ErrorMessage('Token has expired.'),
    ).toTaskLeft<String>();

// Option -> CustomGuardEither
CustomGuardEither<AuthException, String> fromOption(Option<String> session) =>
    session.toCustomGuardEither(
      () => const AuthException(
        value: 'none',
        statusCode: 401,
        message: ErrorMessage('No active session.'),
      ),
    );
```

---

## 📦 Installation

Requires Dart SDK `^3.6.0` (Dot shorthands such as `.new('...')` and `.format` are supported on Dart `3.10+`).

```yaml
dependencies:
  error_guard: ^1.2.1
  error_guard_fpdart: ^1.0.1
  fpdart: ^1.2.0
```

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_fpdart/error_guard_fpdart.dart';
```
