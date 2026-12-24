# AGENTS.md (`error_guard_bloc`)

Package-specific instructions for `packages/error_guard_bloc`. See root [`../../AGENTS.md`](../../AGENTS.md) for monorepo-wide rules.

## Scope & Invariants

- **Dependencies**: Pure Dart only (`bloc: ^9.0.0`, `error_guard: ^1.1.0`, `sdk: ^3.6.0`). Do **not** depend on `flutter_bloc` or `flutter`.
- **Respect `@protected` Boundaries**:
  - `BlocBase.addError` is `@protected`. Keep `ErrorGuardBlocMixin<S> on BlocBase<S>` as a `mixin` (never convert it to an `extension` that ignores `invalid_use_of_protected_member`).
- **Observer Routing Rules**:
  - `ErrorGuardBlocObserverMixin.onError` MUST call `super.onError(bloc, error, stackTrace)` and route `CheckedException` → `onCheckedException`, `UncheckedError` → `onUncheckedError` (using `error.stackTrace ?? stackTrace`), and all other errors → `onUnknownError`.
  - `ErrorGuardBlocObserver` MUST forward all lifecycle hooks (`onCreate`, `onEvent`, `onChange`, `onTransition`, `onError`, `onClose`) to `delegate` when provided.
- **Public Exports**: Export all public types/mixins/typedefs via `lib/src/index.dart` (re-exported by `lib/error_guard_bloc.dart`).

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
