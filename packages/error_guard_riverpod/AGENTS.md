# AGENTS.md (`error_guard_riverpod`)

Package-specific instructions for `packages/error_guard_riverpod`. See root [`../../AGENTS.md`](../../AGENTS.md) for monorepo-wide rules.

## Scope & Invariants

- **Dependencies**: Pure Dart `riverpod: ^3.0.0` and `error_guard: ^1.2.1` (`pubspec.yaml` declares `sdk: ^3.6.0`, and `riverpod: ^3.0.0` requires Dart `>=3.7.0`). Do **not** depend on `flutter_riverpod` or `flutter` so both pure Dart and Flutter apps can use this package.
- **Observer Routing Rules**:
  - `ErrorGuardProviderObserver.providerDidFail` MUST route `CheckedException` → `onCheckedException`, `UncheckedError` → `onUncheckedError` (preferring `error.stackTrace ?? stackTrace`), and all other errors → `onUnknownError`.
- **`AsyncValue` Extensions**:
  - Keep `ErrorGuardAsyncValueX<T>` pure and side-effect free (`checkedExceptionOrNull`, `uncheckedErrorOrNull`, `hasCheckedException`, `hasUncheckedError`, `whenGuarded`).
- **File Layout**: Single-file library (`lib/error_guard_riverpod.dart`) — do **not** introduce a `lib/src/` folder unless the package grows to 3+ implementation files.
- **Tests**: Always dispose `ProviderContainer` via `addTearDown(container.dispose)`.

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
