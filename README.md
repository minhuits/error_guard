# Error Guard Monorepo 🛡️

A declarative error-handling suite for Dart and Flutter built with modern Dart 3.13+ idioms.

## Packages

| Package | Description | Version |
| :--- | :--- | :--- |
| [`error_guard`](packages/error_guard) | Zero-dependency core error-handling library with `CheckedException`, `UncheckedError`, type promotion, `ErrorMessage`, `cause`, `toMap()`, and `Future` guards. | `1.1.0` |
| [`error_guard_fpdart`](packages/error_guard_fpdart) | Functional programming (`fpdart`) extensions and guards bridging `Either`, `TaskEither`, and `Option` with `error_guard`. | `1.0.0` |

## Development

This repository uses a Dart Pub Workspace (`sdk: ^3.6.0`):

```sh
dart pub get
dart analyze
dart test packages/error_guard/test packages/error_guard_fpdart/test
```
