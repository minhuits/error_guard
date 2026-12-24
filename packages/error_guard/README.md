# Error Guard 🛡️

`error_guard` is a declarative error-handling library for Dart and Flutter designed to manage exceptions and errors cleanly and safely (Dart `^3.6.0`, with full Dot Shorthands support on Dart 3.10+).

Beyond simple `if-throw` statements, it improves debugging and observability through **Type Promotion**, **Runtime Type Tracking**, **Null-Safe `ErrorMessage`**, **Exception Chaining (`cause`)**, **Dart Core Templates**, **Async (`Future`) Guards**, and **Structured Logging (`toMap()`)**.

---

## 🌟 Key Features

* **Type-Based Separation & Safe Extensibility**: Distinguishes between `CheckedException` and `UncheckedError` while providing `CustomCheckedException` and `CustomUncheckedError` (`abstract base class`) for strongly typed domain exceptions without losing `sealed` exhaustiveness.
* **Null-Safe `ErrorMessage` with Backwards Compatibility**: Pass `errorMessage: .new('...')` without `locale: null`, while legacy `message: (english: '...', locale: null)` calls continue working and automatically convert into `ErrorMessage`.
* **Dart Core Templates**: Wrap standard `dart:core` exceptions and errors (`FormatException`, `ArgumentError`, `RangeError`, `IndexError`, `ParallelWaitError`, etc.) with dot shorthands (`.format`, `.outOfRange`, `.parallelWait`).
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
    errorMessage: .new('User profile not found.'),
  );

  print(currentUser.name);
}
```

### 2. Async Validation & Type Promotion (`FutureNullableErrorGuardX`)

Chain validation directly on `Future<T?>` or `Future<T>` without extra parentheses.

```dart
Future<User> loadActiveUser(Future<User?> userFuture) async {
  return userFuture.throwCheckedIfOrNull(
    (u) => !u.isActive,
    prefix: 'Auth',
    errorMessage: .new('Active user not found.'),
  );
}
```

### 3. Condition Validation (`ErrorGuardX`)

Declaratively throw exceptions when business rules are violated.

```dart
void validateAge(int age) {
  age.throwCheckedIf(
    (v) => v < 19,
    prefix: 'Auth',
    errorMessage: .new('Adult certification required.', locale: '성인 인증이 필요합니다.'),
  );
}
```

### 4. Dart Core Templates with Dot Shorthands

Create or throw standardized `dart:core` exceptions and errors concisely.

```dart
final formatEx = CheckedException.dartCore(
  value: 'abc',
  info: .format,
  offset: 0,
);

final indexErr = UncheckedError.dartCore(
  value: 10,
  info: .outOfIndex,
  name: 'items',
  start: 0,
  end: 4,
  length: 5,
);

// Or directly via extension methods:
final parsed = input.throwDartExceptionIf(
  (v) => v.isEmpty,
  info: .format,
  offset: 0,
);
```

### 5. Exception Chaining (`cause`) & Structured Logging (`toMap()`)

Preserve original errors and export structured metadata for monitoring tools.

```dart
try {
  int.parse('not-a-number');
} catch (originalError) {
  final ex = 'not-a-number'.toCheckedException(
    prefix: 'Parsing',
    errorMessage: .new('Failed to parse numeric input.'),
    cause: originalError,
  );

  print(ex);
  print(ex.toMap());
}
```

### 6. Custom Domain Exceptions (`CustomCheckedException` / `CustomUncheckedError`)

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

## 📦 Installation & Exports

Requires Dart SDK `^3.6.0` (Dot shorthands like `.new('...')` and `.format` work on Dart `3.10+`). Add `error_guard` to your `pubspec.yaml` and import:

```dart
import 'package:error_guard/error_guard.dart';
```
