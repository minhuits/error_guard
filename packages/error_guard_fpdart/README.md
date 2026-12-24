# error_guard_fpdart 🛡️

Official [`fpdart`](https://pub.dev/packages/fpdart) companion package for [`error_guard`](https://pub.dev/packages/error_guard).

Bridges `Either`, `TaskEither`, and `Option` with `CheckedException` and `UncheckedError` while keeping `error_guard` itself zero-dependency.

---

## 🌟 Key Features

* **Concise Type Aliases**: `GuardEither<T, R>`, `GuardTaskEither<T, R>`, `GuardResult<R>`, `GuardTask<R>`, `CustomGuardEither<E, R>`, and `CustomGuardTaskEither<E, R>`.
* **Value & Nullable Extensions**: `toEitherIf`, `toDartEitherIf`, `toEitherIfNull`, `toEitherIfOrNull`, `toTaskEitherIfNull`, `toTaskEitherIfOrNull`, plus `toCustom*` variants for `CustomCheckedException` subclasses.
* **Pipeline Bridges**: `CustomCheckedException.toLeft` / `toTaskLeft`, `Option.toGuardEither` / `toCustomGuardEither`, `Either.guardIf`, `TaskEither.guardIf`, and `Future.toGuardTaskEither`.
* **Checked vs Unchecked Boundary (`FpErrorGuard`)**: Captures `CheckedException` and standard `Exception` into `Left`, while allowing programmer bugs (`Error` / `UncheckedError`) to propagate uncaught.

---

## 🚀 Usage

```dart
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_fpdart/error_guard_fpdart.dart';

GuardEither<String?, UserProfile> getUser(String? id) => id
    .toEitherIfNull(
      prefix: 'Storage',
      errorMessage: .new('ID is required.', locale: 'ID가 필요합니다.'),
    )
    .map((_) => UserProfile('GuardAdmin'));

GuardTask<int> parseRemoteCount(Future<String> raw) => FpErrorGuard.runAsync(
  () async => int.parse(await raw),
  prefix: 'Parsing',
  errorMessage: .new('Invalid count payload.'),
);
```
