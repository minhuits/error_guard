# `error_guard_bloc` Reference

Use `error_guard_bloc` (`^1.0.1`) with `bloc: ^9.0.0` (works with both `bloc`
and `flutter_bloc`).

## 1. Global Error Routing

### Plug-and-Play Observer
```dart
import 'package:bloc/bloc.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';

Bloc.observer = ErrorGuardBlocObserver(
  onCheckedException: (bloc, ex, stackTrace) {
    // Predictable failure -> warning log or UI notification
    logger.warning(ex.toString(), ex.toMap());
  },
  onUncheckedError: (bloc, err, stackTrace) {
    // Programmer bug -> fatal crash report (stackTrace prefers err.stackTrace)
    crashlytics.recordError(err, stackTrace);
  },
  onUnknownError: (bloc, err, stackTrace) {
    crashlytics.recordError(err, stackTrace);
  },
  delegate: existingObserver, // optional: forwards all lifecycle hooks
);
```

### Mixing into an Existing Custom `BlocObserver`
Use `ErrorGuardBlocObserverMixin` when you already maintain a custom
`BlocObserver` class:
```dart
class AppBlocObserver extends BlocObserver with ErrorGuardBlocObserverMixin {
  @override
  void onCheckedException(
    BlocBase<dynamic> bloc,
    CheckedException<Object?> exception,
    StackTrace stackTrace,
  ) { ... }

  @override
  void onUncheckedError(
    BlocBase<dynamic> bloc,
    UncheckedError<Object?> error,
    StackTrace stackTrace,
  ) { ... }
}
```

## 2. Reporting Errors Inside `Bloc` / `Cubit`

Mix `ErrorGuardBlocMixin<State>` into your `Bloc` or `Cubit` to report
structured errors while respecting Bloc's `@protected` `addError` boundary:

```dart
class AuthCubit extends Cubit<String?> with ErrorGuardBlocMixin<String?> {
  AuthCubit() : super(null);

  void login(String? token) {
    if (token == null || token.isEmpty) {
      addCheckedError(
        value: token,
        prefix: 'Auth',
        errorMessage: const ErrorMessage('Token is required.'),
      );
      return;
    }
    emit(token);
  }
}
```

Available mixin methods: `addCheckedError`, `addUncheckedError`,
`addDartException`, `addDartError`.
