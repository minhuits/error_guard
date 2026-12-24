# Changelog

## [1.0.1] - 2026-12-24

### Changed

* **Internal Deduplication & Layout**: Delegated message resolution to `ErrorMessage.resolve` (`error_guard: ^1.2.1`) and flattened `lib/` to 2 files (`error_guard_bloc.dart`, `bloc_mixin.dart`) without a `src/` folder.

## [1.0.0] - 2026-12-24

### Added

* **`ErrorGuardBlocObserver`**: Ready-to-use `BlocObserver` routing `CheckedException`, `UncheckedError`, and unknown errors with optional `delegate` observer forwarding.
* **`ErrorGuardBlocObserverMixin`**: Mixin for existing custom `BlocObserver` classes providing `onCheckedException`, `onUncheckedError`, and `onUnknownError` hooks.
* **`ErrorGuardBlocMixin`**: `BlocBase` mixin (`addCheckedError`, `addUncheckedError`, `addDartException`, `addDartError`) respecting Bloc's `@protected` `addError` boundary.
