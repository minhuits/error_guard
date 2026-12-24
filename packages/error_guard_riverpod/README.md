# error_guard_riverpod 🛡️

Official [`riverpod`](https://pub.dev/packages/riverpod) companion package for [`error_guard`](https://pub.dev/packages/error_guard).

Provides `ErrorGuardProviderObserver` and `AsyncValue` extensions (`whenGuarded`, `checkedExceptionOrNull`, `uncheckedErrorOrNull`) to cleanly separate `CheckedException` and `UncheckedError` across Riverpod providers—while keeping `error_guard` zero-dependency.

Works seamlessly with both pure Dart `riverpod` and `flutter_riverpod`.

---

## 🌟 Key Features

* **`ErrorGuardProviderObserver`**: Automatically routes `providerDidFail` errors into `onCheckedException`, `onUncheckedError` (preserving `error.stackTrace`), and `onUnknownError`.
* **`ErrorGuardAsyncValueX` (`AsyncValue<T>` Extensions)**:
  * `whenGuarded(...)`: Exhaustively branches across `data`, `loading`, `checkedException`, `uncheckedError`, and `unknownError`.
  * `checkedExceptionOrNull`, `uncheckedErrorOrNull`, `hasCheckedException`, `hasUncheckedError`.
* **Pure Dart**: Compatible with `riverpod: ^3.0.0` and `flutter_riverpod` (Dart SDK `>=3.7.0`).

---

## 🚀 Usage Examples

### 1. Global Provider Error Routing (`ErrorGuardProviderObserver`)

```dart
import 'package:error_guard_riverpod/error_guard_riverpod.dart';
import 'package:riverpod/riverpod.dart';

final container = ProviderContainer(
  observers: [
    ErrorGuardProviderObserver(
      onCheckedException: (context, ex, stackTrace) {
        // Predictable business failure -> warning log
        print('Checked [${context.provider.runtimeType}]: ${ex.toMap()}');
      },
      onUncheckedError: (context, err, stackTrace) {
        // Programmer / system defect -> Sentry / Crashlytics
        print('FATAL [${context.provider.runtimeType}]: $err');
      },
    ),
  ],
);
```

### 2. Guarded `AsyncValue` Branching (`whenGuarded`)

```dart
final message = asyncUser.whenGuarded(
  data: (user) => 'Hello, ${user.name}',
  loading: () => 'Loading...',
  checkedException: (ex, _) => ex.message.localizedOrEnglish,
  uncheckedError: (err, _) => 'Internal error (${err.prefix})',
  unknownError: (err, _) => 'Unexpected error: $err',
);
```

---

## 📦 Installation

Requires Dart SDK `>=3.7.0` (via `riverpod: ^3.0.0`).

```yaml
dependencies:
  error_guard: ^1.2.1
  error_guard_riverpod: ^2.0.0
  riverpod: ^3.0.0
```

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_riverpod/error_guard_riverpod.dart';
```
