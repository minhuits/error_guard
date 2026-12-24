# error_guard_bloc 🛡️

Official [`bloc`](https://pub.dev/packages/bloc) companion package for [`error_guard`](https://pub.dev/packages/error_guard).

Automatically routes `Bloc` and `Cubit` errors reported via `BlocObserver.onError` into `CheckedException`, `UncheckedError`, and unknown errors—while keeping `error_guard` itself zero-dependency.

---

## 🌟 Key Features

* **`ErrorGuardBlocObserver`**: Plug-and-play `BlocObserver` with `onCheckedException`, `onUncheckedError`, and `onUnknownError` callbacks, plus optional `delegate` forwarding to your existing observer.
* **`ErrorGuardBlocObserverMixin`**: Mix into any custom `BlocObserver` to add structured `error_guard` routing without rewriting lifecycle hooks.
* **`ErrorGuardBlocMixin` (`BlocBase` Mixin)**: Report structured failures directly inside any `Bloc` or `Cubit` via `addCheckedError`, `addUncheckedError`, `addDartException`, and `addDartError` while respecting Bloc's `@protected` `addError` encapsulation.
* **Pure Dart**: Works seamlessly with both `package:bloc` and `package:flutter_bloc`.

---

## 🚀 Usage Examples

### 1. Plug-and-Play `ErrorGuardBlocObserver`

```dart
import 'package:bloc/bloc.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';

void main() {
  Bloc.observer = ErrorGuardBlocObserver(
    onCheckedException: (bloc, ex, stackTrace) {
      // Predictable business failure -> warning log / user feedback
      print('Checked [${bloc.runtimeType}]: ${ex.toMap()}');
    },
    onUncheckedError: (bloc, err, stackTrace) {
      // Programmer / system defect -> report to Sentry / Crashlytics
      print('FATAL [${bloc.runtimeType}]: $err');
    },
    onUnknownError: (bloc, err, stackTrace) {
      print('Unknown [${bloc.runtimeType}]: $err');
    },
  );
}
```

### 2. Mixin for Existing Custom `BlocObserver`

```dart
class AppBlocObserver extends BlocObserver with ErrorGuardBlocObserverMixin {
  @override
  void onCheckedException(
    BlocBase<dynamic> bloc,
    CheckedException<Object?> exception,
    StackTrace stackTrace,
  ) {
    // Handle CheckedException & CustomCheckedException
  }

  @override
  void onUncheckedError(
    BlocBase<dynamic> bloc,
    UncheckedError<Object?> error,
    StackTrace stackTrace,
  ) {
    // Handle UncheckedError & CustomUncheckedError
  }
}
```

### 3. Reporting Errors from `Bloc` / `Cubit` (`ErrorGuardBlocMixin`)

```dart
import 'package:bloc/bloc.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';

class AuthCubit extends Cubit<String?> with ErrorGuardBlocMixin<String?> {
  AuthCubit() : super(null);

  void validateToken(String? token) {
    if (token == null || token.isEmpty) {
      addCheckedError(
        value: token,
        prefix: 'Auth',
        errorMessage: const ErrorMessage(
          'Token is required.',
          locale: '토큰이 필요합니다.',
        ),
      );
      return;
    }
    emit(token);
  }
}
```

---

## 📦 Installation

Requires Dart SDK `^3.6.0`.

```yaml
dependencies:
  bloc: ^9.0.0
  error_guard: ^1.1.0
  error_guard_bloc: ^1.0.0
```

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';
```
