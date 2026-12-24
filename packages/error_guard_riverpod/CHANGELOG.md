# Changelog

## [1.0.1] - 2026-12-24

### Changed

* **Internal Layout**: Flattened to a single-file library (`lib/error_guard_riverpod.dart`) without a `src/` folder.

## [1.0.0] - 2026-12-24

### Added

* **`ErrorGuardProviderObserver`**: `ProviderObserver` automatically routing `providerDidFail` errors into `onCheckedException`, `onUncheckedError`, and `onUnknownError`.
* **`ErrorGuardAsyncValueX`**: `AsyncValue<T>` extensions (`whenGuarded`, `checkedExceptionOrNull`, `uncheckedErrorOrNull`, `hasCheckedException`, `hasUncheckedError`).
