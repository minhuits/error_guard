# `error_guard_riverpod` Reference

Use `error_guard_riverpod` (`^1.0.1`) with `riverpod: ^2.6.1` (compatible with
both pure Dart `riverpod` and `flutter_riverpod`).

## 1. Global Provider Error Routing (`ErrorGuardProviderObserver`)

Attach `ErrorGuardProviderObserver` to `ProviderScope` (Flutter) or
`ProviderContainer` (Dart) to separate predictable failures from programmer bugs:

```dart
import 'package:error_guard_riverpod/error_guard_riverpod.dart';
import 'package:riverpod/riverpod.dart';

final container = ProviderContainer(
  observers: [
    ErrorGuardProviderObserver(
      onCheckedException: (provider, ex, stackTrace, container) {
        logger.warning(ex.toString(), ex.toMap());
      },
      onUncheckedError: (provider, err, stackTrace, container) {
        // stackTrace automatically prefers err.stackTrace
        crashlytics.recordError(err, stackTrace);
      },
      onUnknownError: (provider, err, stackTrace, container) {
        crashlytics.recordError(err, stackTrace);
      },
    ),
  ],
);
```

## 2. Guarded `AsyncValue` Inspection & Branching

Use `ErrorGuardAsyncValueX` on any `AsyncValue<T>`:
- Getters: `checkedExceptionOrNull`, `uncheckedErrorOrNull`,
  `hasCheckedException`, `hasUncheckedError`.
- Exhaustive branching with `whenGuarded`:

```dart
final String message = asyncUser.whenGuarded(
  data: (user) => 'Welcome, ${user.name}',
  loading: () => 'Loading...',
  checkedException: (ex, _) => ex.message.localizedOrEnglish,
  uncheckedError: (err, _) => 'Internal error (${err.prefix})',
  unknownError: (err, _) => 'Unexpected error: $err',
);
```
