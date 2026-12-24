# Error Guard Monorepo 🛡️

A declarative error-handling suite for Dart and Flutter (`sdk: ^3.6.0`, with full Dot Shorthands support on Dart `3.10+`).

## Packages

| Package | Description | Version |
| :--- | :--- | :--- |
| [`error_guard`](packages/error_guard) | Zero-dependency core error-handling library with `CheckedException`, `UncheckedError`, `CustomCheckedException`, `CustomUncheckedError`, type promotion, `ErrorMessage`, `cause`, `toMap()`, and `Future` guards. | `1.2.2` |
| [`error_guard_bloc`](packages/error_guard_bloc) | Optional [`bloc`](https://pub.dev/packages/bloc) companion package with `ErrorGuardBlocObserver`, `ErrorGuardBlocObserverMixin`, and `ErrorGuardBlocMixin`. | `1.0.1` |
| [`error_guard_dio`](packages/error_guard_dio) | Optional [`dio`](https://pub.dev/packages/dio) companion package with `DioGuardException`, `guardDio`/`guardDioData`, and `ErrorGuardDioInterceptor`. | `1.0.1` |
| [`error_guard_fpdart`](packages/error_guard_fpdart) | Optional [`fpdart`](https://pub.dev/packages/fpdart) companion package bridging `Either`, `TaskEither`, and `Option` with `error_guard`. | `1.0.1` |
| [`error_guard_riverpod`](packages/error_guard_riverpod) | Optional [`riverpod`](https://pub.dev/packages/riverpod) companion package with `ErrorGuardProviderObserver` and `AsyncValue.whenGuarded`. | `1.0.1` |

## AI Agent Skill

Using an AI coding agent (Antigravity, Claude Code, Cursor, Codex, etc.)? Copy [`skills/error-guard`](skills/error-guard) into your project's skills directory (e.g. `.agents/skills/error-guard`) so your agent follows `error_guard` best practices across core, `bloc`, `dio`, `fpdart`, and `riverpod`.

## Development

This repository uses a Dart Pub Workspace (`sdk: ^3.6.0`):

```sh
dart pub get
dart analyze
(cd packages/error_guard && dart test)
(cd packages/error_guard_bloc && dart test)
(cd packages/error_guard_dio && dart test)
(cd packages/error_guard_fpdart && dart test)
(cd packages/error_guard_riverpod && dart test)
```
