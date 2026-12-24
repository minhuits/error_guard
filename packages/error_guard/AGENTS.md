# AGENTS.md (`error_guard`)

Package-specific instructions for `packages/error_guard`. See root [`../../AGENTS.md`](../../AGENTS.md) for monorepo-wide rules.

## Scope & Invariants

- **Zero Runtime Dependencies**: `pubspec.yaml` MUST have **no** `dependencies:` (no `flutter`, no `dartdoc`, no third-party packages). Pure Dart `sdk: ^3.6.0`.
- **Single Public Entrypoint**: All public symbols are exported through `lib/src/index.dart` (re-exported by `lib/error_guard.dart`). Never export private concrete classes (`_FormatException`, `_ArgumentError`, `_OutOfError`).
- **Class Hierarchy**:
  - `BaseException<T>` (`abstract final class`) — owns `value`, `prefix`, `message` (`ErrorMessage`), `cause`, `createMessage`, `toMap`.
  - `CheckedException<T>` & `UncheckedError<T>` (`sealed class`) — exhaustive pattern matching MUST be preserved.
  - `GenericCheckedException<T>` & `GenericUncheckedError<T>` (`final class`).
  - `CustomCheckedException<T>` & `CustomUncheckedError<T>` (`abstract base class`) — the ONLY public subclassing entrypoints.
- **Part Structure**: `lib/src/exception_base.dart` is the library root for `part` files (`exception_checked.dart`, `exception_unchecked.dart`, `exception_message.dart`, `exception_sync_extension.dart`, `exception_future_extension.dart`).
- **Backwards Compatibility**: Keep `Messages` (`typedef`), `MessagesX`, and `@Deprecated('Use errorMessage instead.') Messages? message` parameters in factories and extensions; resolve via `_resolveErrorMessage(errorMessage, message)`.
- **Dart Core Templates**: Keep `DartExceptionMessage` and `DartErrorMessage` aligned with current `dart:core` (do not re-add deprecated `IntegerDivisionByZeroException`).

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
