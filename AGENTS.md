# AGENTS.md

Instructions and engineering invariants for AI coding agents working in the `error_guard` monorepo. See [`ROADMAP.md`](ROADMAP.md) for tracked follow-ups and agent-actionable improvement tasks.

## 1. Repository Overview & Core Philosophy

`error_guard` is a **pure Dart** monorepo managed with **Dart Pub Workspaces** (`sdk: ^3.6.0`).

- **Mission**: Bring Java-like clarity between predictable business failures (`CheckedException`) and programmer/system defects (`UncheckedError`) without violating Dart's `Exception`/`Error` design, null-safety type promotion, or zero-overhead ergonomics.
- **Zero-Dependency Core**: `packages/error_guard` MUST remain **0 runtime dependencies** and **pure Dart** (never add `flutter`, `dartdoc`, `fpdart`, `bloc`, `dio`, `riverpod`, or any third-party runtime dependency to `packages/error_guard/pubspec.yaml`).
- **Opt-In Companion Packages**: Ecosystem integrations live in separate pure-Dart companion packages under `packages/`.

## 2. Monorepo Layout

| Package | Path | Role |
| :--- | :--- | :--- |
| `error_guard` | `packages/error_guard` | Core library (`CheckedException`, `UncheckedError`, `CustomCheckedException`, `CustomUncheckedError`, `ErrorMessage`, `Messages`, sync & `Future` extensions) |
| `error_guard_bloc` | `packages/error_guard_bloc` | `ErrorGuardBlocObserver`, `ErrorGuardBlocObserverMixin`, `ErrorGuardBlocMixin` (`bloc`) |
| `error_guard_dio` | `packages/error_guard_dio` | `DioGuardException`, `guardDio`/`guardDioData`, `ErrorGuardDioInterceptor` (`dio`) |
| `error_guard_fpdart` | `packages/error_guard_fpdart` | `FpErrorGuard`, `GuardEither`/`CustomGuardEither` typedefs, `fpdart` extensions (`fpdart`) |
| `error_guard_riverpod` | `packages/error_guard_riverpod` | `ErrorGuardProviderObserver`, `AsyncValue.whenGuarded` (`riverpod`) |

## 3. Architecture & Language Invariants

Follow these rules strictly when editing or adding code:

1. **Sealed Core + Safe Custom Extensibility**
   - Keep `CheckedException<T>` and `UncheckedError<T>` as `sealed class`.
   - Keep `GenericCheckedException<T>` and `GenericUncheckedError<T>` as `final class`.
   - Custom domain exceptions/errors extend `CustomCheckedException<T>` or `CustomUncheckedError<T>` (`abstract base class`).
2. **Checked vs Unchecked Boundary**
   - Never swallow `Error` or `UncheckedError` inside functional/async wrappers (`FpErrorGuard`, `guardDio`, etc.). Only capture `CheckedException` and standard `Exception`; let `Error`/`UncheckedError` propagate.
   - Always preserve `error.stackTrace ?? stackTrace` when routing `UncheckedError`.
3. **Message Backwards Compatibility**
   - `BaseException.message` is `final ErrorMessage`.
   - Public APIs accept `ErrorMessage? errorMessage` alongside `@Deprecated('Use errorMessage instead.') Messages? message` and normalize blank/whitespace locales via `ErrorMessage.normalizedLocale`.
4. **Dart `^3.6.0` Compatibility**
   - All packages declare `sdk: ^3.6.0` (the workspace CI tests Dart `3.7.0` and `stable`, because `riverpod: ^3.0.0` requires Dart `>=3.7.0`).
   - Do **not** use Dart 3.8+ null-aware map elements (`'k': ?v`), Dart 3.10+ dot shorthands (`.new(...)`, `.format`), or Dart 3.13+ primary constructors inside library or test files.
   - Keep public constructors and enums dot-shorthand-friendly so Dart 3.10+ consumers can still use `.new(...)` and `.format` at call sites.
   - When testing deprecated APIs within the same package, suppress both codes for `3.7.0` + `stable` compatibility:
     `// ignore: deprecated_member_use, deprecated_member_use_from_same_package`
5. **Documentation, File Layout & Packaging Hygiene**
   - Use `lib/src/` **only when a package has 3 or more implementation files**; packages with 2 or fewer files MUST place them directly under `lib/` without a `src/` folder.
   - Document all public APIs with `///` following Effective Dart (concise first sentence, `[symbol]` references, no `@param`/`@return` tags).
   - Never commit generated `doc/api/` HTML artifacts.
   - Respect `@protected` boundaries (e.g., use `mixin` on `BlocBase` instead of ignoring `invalid_use_of_protected_member`).

## 4. Verification Commands

Run these from the repository root before committing:

```sh
dart pub get
dart format --output=none --set-exit-if-changed packages
dart analyze --fatal-infos
(cd packages/error_guard && dart test)
(cd packages/error_guard_bloc && dart test)
(cd packages/error_guard_dio && dart test)
(cd packages/error_guard_fpdart && dart test)
(cd packages/error_guard_riverpod && dart test)
```

Before releasing any package, confirm 0 warnings:

```sh
(cd packages/<package_name> && dart pub publish --dry-run)
```

## 5. Adding a New Companion Package

1. Create `packages/error_guard_<name>/` with:
   - `pubspec.yaml` (`sdk: ^3.6.0`, `resolution: workspace`, `error_guard: ^1.2.1`, `lints: ^5.0.0`, `test: ^1.25.0`)
   - `analysis_options.yaml` (`include: package:lints/recommended.yaml`)
   - `LICENSE` (copied from root), `README.md`, `CHANGELOG.md`
   - `lib/error_guard_<name>.dart`, `lib/src/index.dart`, `example/main.dart`, `test/error_guard_<name>_test.dart`
2. Register the new package in:
   - Root `pubspec.yaml` (`workspace:`)
   - Root `README.md` (Packages table & test commands)
   - `.github/workflows/ci.yml` (`dart test` & `dart pub publish --dry-run`)

## 6. Git & Release Conventions

- **Commit Style**: Gitmoji + Conventional Commits (`✨ feat:`, `🐛 fix:`, `♻️ refactor:`, `✅ test:`, `📝 docs:`, `🔧 chore:`, `👷 ci:`).
- **Tags**:
  - Core package: `v<major>.<minor>.<patch>` (e.g., `v1.1.0`)
  - Companion packages: `<package_name>-v<major>.<minor>.<patch>` (e.g., `error_guard_dio-v1.0.0`)
- **Publish Order**: Whenever a companion package depends on a new `error_guard` version, publish `packages/error_guard` to pub.dev first, then publish companion packages.
