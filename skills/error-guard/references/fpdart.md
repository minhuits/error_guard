# `error_guard_fpdart` Reference

Use `error_guard_fpdart` (`^1.0.1`) with `fpdart: ^1.2.0`.

## 1. Type Aliases

- General `CheckedException`:
  - `GuardEither<T, R>` = `Either<CheckedException<T>, R>`
  - `GuardTaskEither<T, R>` = `TaskEither<CheckedException<T>, R>`
  - `GuardResult<R>` = `Either<CheckedException<Object?>, R>` (use for multi-step `flatMap`)
  - `GuardTask<R>` = `TaskEither<CheckedException<Object?>, R>`
- Concrete `CustomCheckedException`:
  - `CustomGuardEither<E, R>` = `Either<E, R>`
  - `CustomGuardTaskEither<E, R>` = `TaskEither<E, R>`
  - `CustomGuardResult<R>` / `CustomGuardTask<R>`

## 2. Checked vs Unchecked Execution Boundary (`FpErrorGuard`)

Prefer `FpErrorGuard.run` / `FpErrorGuard.runAsync` (or
`future.toGuardTaskEither(...)`) over raw `TaskEither.tryCatch`:
- `CheckedException` passes through directly into `Left`.
- Standard `Exception` is wrapped in `CheckedException` with `cause: e`.
- `Error` and `UncheckedError` are **never swallowed** and propagate uncaught.

```dart
GuardTask<int> parseCount(Future<String> raw) => FpErrorGuard.runAsync(
  () async => int.parse(await raw),
  prefix: 'Parsing',
  errorMessage: const ErrorMessage('Invalid count payload.'),
);
```

## 3. Declarative Value, Nullable, Option & Pipeline Extensions

```dart
// Nullable -> Either / TaskEither with type promotion
GuardTaskEither<String?, String> validateName(String? name) => name
    .toTaskEitherIfOrNull(
      (v) => v.isEmpty,
      prefix: 'Validation',
      errorMessage: const ErrorMessage('Name cannot be empty.'),
    )
    .map((valid) => valid.trim());

// Option -> GuardEither & mid-pipeline guardIf
GuardResult<int> requirePositive(Option<int> value) => value
    .toGuardEither(prefix: 'Value')
    .guardIf(
      (v) => v <= 0,
      prefix: 'Value',
      errorMessage: const ErrorMessage('Value must be positive.'),
    );
```

## 4. Custom Domain Exceptions in `fpdart`

Preserve concrete `CustomCheckedException` types with `toCustom*` and
`toLeft`/`toTaskLeft`:

```dart
CustomGuardEither<AuthException, String> validateToken(String? token) =>
    token.toCustomEitherIfNull(
      () => const AuthException(value: 'null', statusCode: 401),
    );
```
