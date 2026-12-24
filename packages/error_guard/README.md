# Error Guard 🛡️

`error_guard` is a zero-dependency, declarative error-handling library for Dart and Flutter designed to manage exceptions and errors cleanly and safely (Dart `^3.6.0`, with full Dot Shorthands support on Dart `3.10+`).

Beyond simple `if-throw` statements, it improves debugging and observability through **Type Promotion**, **Runtime Type Tracking**, **Null-Safe `ErrorMessage`**, **Exception Chaining (`cause`)**, **Dart Core Templates**, **Async (`Future`) Guards**, **Custom Domain Subclassing**, and **Structured Logging (`toMap()`)**.

---

## 🌟 Key Features

* **Type-Based Separation & Safe Extensibility**: Distinguishes between `CheckedException` (predictable business failures) and `UncheckedError` (programmer/system defects with `StackTrace`), while providing `CustomCheckedException` and `CustomUncheckedError` (`abstract base class`) for strongly typed domain exceptions without losing `sealed` exhaustiveness.
* **Flexible `ErrorMessage` (`Object? locale`)**: Omit `locale: null` cleanly with `const ErrorMessage('...')` (or `.new('...')` on Dart `3.10+`), pass plain localized strings OR typed `enum` error codes / i18n keys for UI-layer localization (`intl` / `slang`), while legacy `message: (english: '...', locale: null)` calls continue working automatically.
* **Dart Core Templates**: Wrap standard `dart:core` exceptions and errors (`FormatException`, `ArgumentError`, `RangeError`, `IndexError`, `ParallelWaitError`, etc.) with structured metadata (`offset`, `name`, `start`, `end`, `length`).
* **Intelligent Type Tracking**: Compares the expected static type (`T`) with the actual `runtimeType` to produce logs such as `value = null (Null as String?)`.
* **Safe Type Promotion (Sync & Async)**: Validates nullable values (`T?` and `Future<T?>`) and immediately promotes them to non-nullable `T` without `!`.
* **Exception Chaining (`cause`)**: Preserves original underlying exceptions when wrapping external failures.
* **Structured Logging (`toMap()`)**: Exports structured maps ready for Sentry, Crashlytics, or JSON loggers.

---

## 🚀 Getting Started

### 1. Null Check & Type Promotion (`NullableErrorGuardX`)

Validate nullable data and promote it to a non-nullable type immediately.

```dart
void processUser(User? user) {
  // Returns User on success (User? -> User)
  final currentUser = user.throwCheckedIfNull(
    prefix: 'User',
    errorMessage: const ErrorMessage('User profile not found.'),
  );

  print(currentUser.name);
}
```

### 2. Unchecked System / Programmer Errors (`UncheckedError`)

Use `throwUncheckedIfNull` or `throwUncheckedIf` when a violation represents a broken invariant or developer mistake. `StackTrace` is captured automatically.

```dart
void initClient(String? apiKey) {
  final validKey = apiKey.throwUncheckedIfNull(
    prefix: 'Config',
    errorMessage: const ErrorMessage(
      'API Key is missing. Check your environment variables.',
      locale: 'API 키가 누락되었습니다. 환경 변수를 확인하세요.',
    ),
  );

  print('Initialized with key length: ${validKey.length}');
}
```

### 3. Async Validation & Type Promotion (`FutureNullableErrorGuardX`)

Chain validation directly on `Future<T?>` or `Future<T>` without extra parentheses.

```dart
Future<User> loadActiveUser(Future<User?> userFuture) async {
  return userFuture.throwCheckedIfOrNull(
    (u) => !u.isActive,
    prefix: 'Auth',
    errorMessage: const ErrorMessage('Active user not found.'),
  );
}
```

### 4. Condition Validation (`ErrorGuardX`)

Declaratively throw exceptions when business rules are violated.

```dart
void validateAge(int age) {
  age.throwCheckedIf(
    (v) => v < 19,
    prefix: 'Auth',
    errorMessage: const ErrorMessage(
      'Adult certification required.',
      locale: '성인 인증이 필요합니다.',
    ),
  );
}
```

### 5. Dart Core Templates

Create or throw standardized `dart:core` exceptions and errors concisely.

```dart
final formatEx = CheckedException.dartCore(
  value: 'abc',
  info: DartExceptionMessage.format,
  offset: 0,
);

final indexErr = UncheckedError.dartCore(
  value: 10,
  info: DartErrorMessage.outOfIndex,
  name: 'items',
  start: 0,
  end: 4,
  length: 5,
);

// Or directly via extension methods:
final parsed = input.throwDartExceptionIf(
  (v) => v.isEmpty,
  info: DartExceptionMessage.format,
  offset: 0,
);
```

*(On Dart `3.10+`, you can use dot shorthands such as `errorMessage: .new('...')`, `info: .format`, and `info: .outOfIndex`.)*

### 6. Exception Chaining (`cause`) & Structured Logging (`toMap()`)

Preserve original errors and export structured metadata for monitoring tools.

```dart
try {
  int.parse('not-a-number');
} catch (originalError) {
  final ex = 'not-a-number'.toCheckedException(
    prefix: 'Parsing',
    errorMessage: const ErrorMessage('Failed to parse numeric input.'),
    cause: originalError,
  );

  print(ex);
  print(ex.toMap());
}
```

### 7. Custom Domain Exceptions (`CustomCheckedException` / `CustomUncheckedError`)

Extend `CustomCheckedException` or `CustomUncheckedError` when you need strongly typed domain exceptions while keeping `CheckedException` / `UncheckedError` exhaustive pattern matching.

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
  Map<String, Object?> toMap() => {...super.toMap(), 'statusCode': statusCode};
}
```

---

## 🧩 Companion Package (`fpdart`)

Using [`fpdart`](https://pub.dev/packages/fpdart)? Check out the optional companion package [`error_guard_fpdart`](https://github.com/minhuits/error_guard/tree/master/packages/error_guard_fpdart) for `Either`, `TaskEither`, `Option` extensions, and `FpErrorGuard`.

---

## 📦 Installation & Exports

Requires Dart SDK `^3.6.0` (Dot shorthands work on Dart `3.10+`).

```yaml
dependencies:
  error_guard: ^1.2.2
```

```dart
import 'package:error_guard/error_guard.dart';
```
