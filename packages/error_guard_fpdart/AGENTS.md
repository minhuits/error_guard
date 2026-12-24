# AGENTS.md (`error_guard_fpdart`)

Package-specific instructions for `packages/error_guard_fpdart`. See root [`../../AGENTS.md`](../../AGENTS.md) for monorepo-wide rules.

## Scope & Invariants

- **Dependencies**: Pure Dart only (`error_guard: ^1.1.0`, `fpdart: ^1.2.0`, `sdk: ^3.6.0`). Do **not** depend on `flutter`.
- **Checked vs Unchecked Boundary (Critical)**:
  - `FpErrorGuard.run` and `FpErrorGuard.runAsync` MUST catch `CheckedException<Object?>` (passing it through untouched in `Left`) and `Exception` (wrapping with `cause`), and MUST **never** catch `Error` or `UncheckedError`.
- **Type Alias Consistency**:
  - Keep `GuardEither<T, R>`, `GuardTaskEither<T, R>`, `GuardResult<R>`, `GuardTask<R>` for general `CheckedException`, and `CustomGuardEither<E, R>`, `CustomGuardTaskEither<E, R>`, `CustomGuardResult<R>`, `CustomGuardTask<R>` for `CustomCheckedException` subclasses.
- **Custom Exception Type Preservation**:
  - `toCustom*` extensions and `CustomCheckedExceptionFpX` (`toLeft`, `toTaskLeft`) MUST preserve the concrete subtype `E extends CustomCheckedException<Object?>` on the `Left` side.
- **File Layout**: Uses `lib/src/` (3 implementation files: `fp_extensions.dart`, `fp_guard.dart`, `fp_typedefs.dart` + `index.dart`).
- **Backwards Compatibility**: Keep optional `@Deprecated('Use errorMessage instead.') Messages? message` parameters resolved via `_resolveMessage`.

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
