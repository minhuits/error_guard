# Changelog

## [2.0.1] - 2026-12-24

### Changed

* Updated Dart SDK constraint and documentation to `^3.7.0` to match `riverpod: ^3.0.0`.

## [2.0.0] - 2026-12-24

### Breaking Changes

* **Riverpod 3.x Support (`riverpod: ^3.0.0`)**: Migrated `ErrorGuardProviderObserver` and handler typedefs (`RiverpodCheckedExceptionHandler`, `RiverpodUncheckedErrorHandler`, `RiverpodUnknownErrorHandler`) from `(provider, error, stackTrace, container)` to Riverpod 3's `(ProviderObserverContext context, error, stackTrace)` signature.

## [1.0.1] - 2026-12-24

### Changed

* **Internal Layout**: Flattened to a single-file library (`lib/error_guard_riverpod.dart`) without a `src/` folder.

## [1.0.0] - 2026-12-24

### Added

* **`ErrorGuardProviderObserver`**: `ProviderObserver` automatically routing `providerDidFail` errors into `onCheckedException`, `onUncheckedError`, and `onUnknownError`.
* **`ErrorGuardAsyncValueX`**: `AsyncValue<T>` extensions (`whenGuarded`, `checkedExceptionOrNull`, `uncheckedErrorOrNull`, `hasCheckedException`, `hasUncheckedError`).
