# Roadmap & Improvement Backlog

Tracked follow-ups and agent-actionable improvements for the `error_guard` monorepo.
See [`AGENTS.md`](AGENTS.md) for architecture invariants and verification commands before picking up any item.

## 1. Maintenance & Release Hygiene (Agent-Actionable)

- [ ] **`error_guard_riverpod` pub.dev formatting score (`v2.0.2` if needed)**
  - **Context**: `v2.0.1` bumped `sdk` to `^3.7.0` (enabling Dart 3.7 tall-style formatting), and the reformatted files were committed in `bbe20b3` after `v2.0.1` was published.
  - **Action**: Check `pana` score on pub.dev for `error_guard_riverpod 2.0.1`. If formatting points are deducted, bump to `2.0.2`, update `CHANGELOG.md` / `README.md`, verify with `dart pub publish --dry-run`, and prepare tag `error_guard_riverpod-v2.0.2`.
- [ ] **Sync companion README updates on next releases**
  - **Context**: `packages/error_guard_bloc/README.md` and `packages/error_guard_fpdart/README.md` were updated on `master` (`^1.2.1` / `^1.0.1`) without a standalone patch publish.
  - **Action**: Include these README updates naturally in the next functional or bugfix release of each package (no standalone docs-only release needed).

## 2. Companion Package Test Coverage (Agent-Actionable)

Core (`error_guard`: 31 tests) and `error_guard_fpdart` (13 tests) have solid coverage, while the remaining companion packages currently focus on happy-path routing.

- [ ] **`packages/error_guard_bloc/test/`**
  - Verify `ErrorGuardBlocObserver` forwards all lifecycle hooks (`onCreate`, `onEvent`, `onChange`, `onTransition`, `onError`, `onClose`) to `delegate`.
  - Verify `ErrorGuardBlocObserverMixin` works when mixed into a custom `BlocObserver` subclass and preserves `super.onError` order.
  - Verify `ErrorGuardBlocMixin` preserves `UncheckedError.stackTrace` and routes unknown errors cleanly.
- [ ] **`packages/error_guard_riverpod/test/`**
  - Verify `ErrorGuardProviderObserver` handles `CheckedException`, `UncheckedError` (preserving `error.stackTrace ?? stackTrace`), unknown errors, and Riverpod 3 `ProviderException` unwrapping.
  - Verify all `ErrorGuardAsyncValueX` getters (`checkedExceptionOrNull`, `uncheckedErrorOrNull`, `hasCheckedException`, `hasUncheckedError`) across `AsyncData`, `AsyncLoading`, and `AsyncError` states.
- [ ] **`packages/error_guard_dio/test/`**
  - Verify `DioExceptionGuardX.toGuardException()` across all `DioExceptionType` branches (`connectionTimeout`, `sendTimeout`, `receiveTimeout`, `badCertificate`, `badResponse`, `cancel`, `connectionError`, `unknown`) and `toMap()` payload fidelity.
  - Verify `ErrorGuardDioInterceptor` invokes `onGuardException` and still calls `handler.next(err)` without breaking downstream interceptors.
  - Verify `guardDio()` and `guardDioData()` never swallow `Error` / `UncheckedError`.

## 3. Distribution & Community Trust (Maintainer-Only)

- [ ] Register a **Verified Publisher** on pub.dev and transfer all 5 packages (`error_guard`, `error_guard_bloc`, `error_guard_dio`, `error_guard_fpdart`, `error_guard_riverpod`).
- [ ] Publish GitHub Releases for notable tags (`v1.2.3`, `error_guard_riverpod-v2.0.0`, etc.) if desired for release visibility.

## Guiding Principle

Keep `error_guard` zero-dependency and avoid speculative feature bloat. Prioritize new features or API changes only when validated by real-world production usage.
