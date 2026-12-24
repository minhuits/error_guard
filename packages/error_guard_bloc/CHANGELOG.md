# Changelog

## [1.0.0] - 2026-12-24

### Added

* **`ErrorGuardBlocObserver`**: Ready-to-use `BlocObserver` routing `CheckedException`, `UncheckedError`, and unknown errors with optional `delegate` observer forwarding.
* **`ErrorGuardBlocObserverMixin`**: Mixin for existing custom `BlocObserver` classes providing `onCheckedException`, `onUncheckedError`, and `onUnknownError` hooks.
* **`ErrorGuardBlocMixin`**: `BlocBase` mixin (`addCheckedError`, `addUncheckedError`, `addDartException`, `addDartError`) respecting Bloc's `@protected` `addError` boundary.
