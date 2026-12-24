# Error Guard Monorepo 🛡️

A declarative error-handling suite for Dart and Flutter (`sdk: ^3.6.0`, with full Dot Shorthands support on Dart `3.10+`).

## Packages

| Package | Description | Version |
| :--- | :--- | :--- |
| [`error_guard`](packages/error_guard) | Zero-dependency core error-handling library with `CheckedException`, `UncheckedError`, `CustomCheckedException`, `CustomUncheckedError`, type promotion, `ErrorMessage`, `cause`, `toMap()`, and `Future` guards. | `1.1.0` |
| [`error_guard_bloc`](packages/error_guard_bloc) | Optional [`bloc`](https://pub.dev/packages/bloc) companion package with `ErrorGuardBlocObserver`, `ErrorGuardBlocObserverMixin`, and `BlocBase` extensions. | `1.0.0` |
| [`error_guard_fpdart`](packages/error_guard_fpdart) | Optional [`fpdart`](https://pub.dev/packages/fpdart) companion package bridging `Either`, `TaskEither`, and `Option` with `error_guard`. | `1.0.0` |

## Development

This repository uses a Dart Pub Workspace (`sdk: ^3.6.0`):

```sh
dart pub get
dart analyze
(cd packages/error_guard && dart test)
(cd packages/error_guard_bloc && dart test)
(cd packages/error_guard_fpdart && dart test)
```
