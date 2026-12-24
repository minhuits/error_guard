# Changelog

## [1.0.1] - 2026-12-24

### Changed

* **Internal Deduplication & Layout**: Delegated message resolution to `ErrorMessage.resolve` (`error_guard: ^1.2.1`), deduplicated `FpErrorGuard` exception wrapping, and renamed `lib/src/fp_error_guard.dart` to `lib/src/fp_guard.dart`.

## [1.0.0] - 2026-12-24

### Added

* **Type Aliases**: Added `GuardEither<T, R>`, `GuardTaskEither<T, R>`, `GuardResult<R>`, `GuardTask<R>`, `CustomGuardEither<E, R>`, and `CustomGuardTaskEither<E, R>`.
* **CustomCheckedException Extensions**: Added `CustomCheckedExceptionFpX` (`toLeft`, `toTaskLeft`) and `toCustomEitherIf`, `toCustomTaskEitherIf`, `toCustomEitherIfNull`, `toCustomEitherIfOrNull`, `toCustomTaskEitherIfNull`, `toCustomTaskEitherIfOrNull`, `toCustomGuardEither`, and `toCustomGuardTaskEither`.
* **Functional Execution Guards**: Added `FpErrorGuard.run` and `FpErrorGuard.runAsync` capturing `CheckedException` and `Exception` into `Left` while letting `Error` and `UncheckedError` propagate.
* **Value & Nullable Extensions**: Added `FpGuardX` (`toEitherIf`, `toDartEitherIf`, `toTaskEitherIf`, `toLeftChecked`) and `NullableFpGuardX` (`toEitherIfNull`, `toEitherIfOrNull`, `toTaskEitherIfNull`, `toTaskEitherIfOrNull`).
* **Pipeline Bridges**: Added `OptionGuardX`, `EitherGuardX`, `TaskEitherGuardX`, and `FutureFpGuardX`.
