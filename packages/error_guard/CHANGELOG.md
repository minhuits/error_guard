# Changelog

## [1.2.3] - 2026-12-24

### Changed

* **Internal Layout**: Extracted `DartExceptionMessage`, `DartErrorMessage`, and their private concrete subclasses (`_FormatException`, `_ArgumentError`, `_OutOfError`) into `lib/src/guard_dart_message.dart`.

## [1.2.2] - 2026-12-24

### Changed

* **Internal Layout & Cleanup**: Reorganized `lib/src/` with consistent `guard_*` and `extension_*` prefixes (`guard_base`, `guard_checked`, `guard_message`, `guard_unchecked`, `extension_sync`, `extension_future`), simplified `BaseException.createMessage`, and consolidated unit tests into `core_test.dart` and `extensions_test.dart`.

## [1.2.1] - 2026-12-24

### Added

* **`ErrorMessage.resolve`**: Added a static helper to resolve `ErrorMessage?`, legacy `Messages?`, and fallback messages cleanly without duplicating resolution logic across companion packages.

### Changed

* **Internal Deduplication**: Simplified `ErrorMessage.normalizedLocale` to reuse `_canonicalLocale`.

## [1.2.0] - 2026-12-24

### Changed

* **Flexible `ErrorMessage.locale` (`Object?`)**: Widened `ErrorMessage.locale` from `String?` to `Object?` so applications can pass either a plain localized `String`, a typed `enum` error code, or an i18n key object (for `intl` / `slang` / ARB lookup in the UI layer). `normalizedLocale` and `toMap()` continue returning JSON-safe `String?`.

## [1.1.0] - 2026-12-23

### Added

* **Public API Exports**: Exported `ErrorMessage`, `CustomCheckedException`, `CustomUncheckedError`, `GenericCheckedException`, `GenericUncheckedError`, `DartExceptionMessage`, `DartErrorMessage`, `Messages`, and `MessagesX` from `package:error_guard/error_guard.dart`.
* **Custom Domain Subclassing**: Added `abstract base class CustomCheckedException<T>` and `abstract base class CustomUncheckedError<T>` so applications can define strongly typed custom exceptions/errors while preserving `sealed` exhaustiveness on `CheckedException` and `UncheckedError`.
* **Null-Safe `ErrorMessage` (`errorMessage` parameter)**: Added immutable `ErrorMessage` value class (with Primary Constructor, `normalizedLocale`, `hasLocale`, `localizedOrEnglish`, `isEmpty`, `const ErrorMessage.empty()`, `ErrorMessage.fromRecord(...)`, `toRecord()`) and `errorMessage: .new('...')` parameter across factories and extensions.
* **Zero-Edit Backwards Compatibility**: Kept legacy `message: (english: ..., locale: ...)` record parameter (marked `@Deprecated('Use errorMessage instead.')`) and automatically converted it to `ErrorMessage` internally.
* **Unified Factory Constructors**: Added `CheckedException.create`, `CheckedException.dartCore`, `UncheckedError.create`, and `UncheckedError.dartCore` supporting dot shorthands (e.g., `info: .format`, `info: .outOfRange`).
* **Latest `dart:core` Alignment**:
  * Added `DartErrorMessage.parallelWait` for Dart 3 `ParallelWaitError`.
  * Added internal `_ArgumentError` metadata (`name`) and enhanced `_OutOfError` metadata (`name`, `start`, `end`, `length`).
* **Exception Chaining (`cause`)**: Added optional `Object? cause` to `BaseException`, factory constructors, and extension methods, automatically included in formatted output and `toMap()`.
* **Structured Logging (`toMap()`)**: Added `toMap()` across `BaseException`, `CheckedException`, `UncheckedError`, and specialized `dart:core` subclasses using null-aware map elements (`'key': ?value`).
* **Async (`Future`) Extensions**: Added `FutureErrorGuardX` (`Future<T>`) and `FutureNullableErrorGuardX` (`Future<T?>`) for direct `async`/`await` validation and type promotion.
* **Dart Core Extension Helpers**: Added `toDartException`, `toDartError`, `throwDartExceptionIf`, and `throwDartErrorIf` to `ErrorGuardX`.

### Changed

* **Wide Dart 3 Compatibility (`sdk: ^3.6.0`)**: Lowered minimum SDK constraint to `^3.6.0` for broad Dart/Flutter compatibility while keeping APIs Dot-Shorthand-friendly on Dart 3.10+.
* **Extension Consolidation**: Consolidated 5 overlapping synchronous extensions into `ErrorGuardX<T>` and `NullableErrorGuardX<T extends Object>`.
* **Consistent Naming**: Unified `DartExceptionMessage` fields (`prefix`, `message`) and `dartCore` parameter names (`locale`) with `DartErrorMessage`.
* **Removed Deprecated Core Entry**: Removed deprecated `DartExceptionMessage.integerDivisionByZero` (superseded by `UnsupportedError` in `dart:core`).

### Fixed

* **Pure Dart Package & Dependency Cleanup**: Removed `flutter` and `dartdoc` runtime dependencies from `pubspec.yaml` (switched to `lints` and `test`), enabling full multi-platform support across Dart CLI, server, web, and Flutter apps.
* **Package Size Cleanup**: Removed stale generated `doc/api/` HTML artifacts from the repository.
* **Locale-Only & Whitespace Formatting**: Fixed `createMessage` emitting an empty `[English]` line when only `locale` was provided, and normalized empty/whitespace-only `locale` values to `null`.
* **Documentation & Examples**: Cleaned up `README.md` and updated `example/lib/main.dart` and `example/lib/fpdart_main.dart`.

## [1.0.3] - 2026-03-24

### Added

* **Generic Exception & Error System**: Introduced `GenericCheckedException` and `GenericUncheckedError` to provide a
  standardized way of handling Dart core exceptions and errors.
* **Structured Data Tracking**: Added the ability to capture the raw `value` and its `runtimeType` within exceptions to
  enable rapid identification of type mismatches during debugging.
* **Dart Core Mapping**: Added `DartExceptionMessage` and `DartErrorMessage` enums to provide consistent error prefixes
  and default messages for common Dart-related failures.
* **Specialized Internal Concrete Classes**:
  * `_FormatException`: Captures specific `offset` data for parsing errors.
  * `_OutOfError`: Captures `start` and `end` range information for index and range-related errors.
  * `_IntegerDivisionByZeroException`: Specifically handles non-finite division results.
* **Factory Methods**: Added `.dartCore()` factory constructors to both `GenericCheckedException` and
  `GenericUncheckedError` for a unified entry point when wrapping standard Dart failures.

### Changed

* **Enhanced Diagnostics**: Improved `createMessage` logic to automatically include type information and structured body
  parts (English/Locale) in the error output.
* **Strict Encapsulation**: Concrete exception subclasses are now private (`_`), forcing the use of the centralized
  factory system and ensuring API stability.
* **Naming Consistency**: Updated internal enum members (e.g., `noSuchMethodNotFound`, `outOfRange`) to prevent naming
  collisions with existing Dart top-level functions or properties.

### Fixed

* **Consistency in Error Output**: Fixed inconsistent string representations by overriding `toString()` to ensure all
  `UncheckedError` instances follow the `prefix + Error` format.
* **StackTrace Handling**: Refined the `UncheckedError` structure to ensure `StackTrace` is properly preserved and
  exposed for logical system errors.

## [1.0.1] - 2026-03-23

### Added

- **Comprehensive Examples**:
  - Added `example/main.dart` covering all core features including Type Promotion and Error/Exception separation.
  - Added `example/fpdart_example.dart` demonstrating seamless integration with functional programming patterns using
    `Either` and `TaskEither`.
- **Project Metadata**: Added `homepage`, `repository`, `issue_tracker`, and `topics` to `pubspec.yaml` for better
  discoverability on pub.dev.

### Changed

- **Documentation Refinement**: Updated all doc comments to use backticks (`` `value` ``) instead of brackets (
  `[value]`) where symbol resolution was not possible, resolving all `dartdoc` warnings.
- **Improved Type Safety**: Refined `message` record types in extension methods to ensure consistent behavior across the
  API.

### Fixed

- **Unresolved Doc References**: Fixed 7 `dartdoc` warnings related to unresolved references in `BaseExceptionX` and
  `BaseExceptionOrNullX`.
- **TaskEither Type Inference**: Corrected a type mismatch in the fpdart example to ensure proper `CheckedException<T>`
  propagation.

All notable changes to this project will be documented in this file.

## [1.0.0] 2026-03-23

### Added

- **Core Architecture**: Introduced `BaseException`, `CheckedException`, and `UncheckedError` for structured error
  handling.
- **Precision Type Tracking**: Added an intelligent tracking engine that compares expected types `($T)` with actual
  `runtimeType` to provide detailed debugging context.
- **Extension Methods**:
  - `BaseExceptionX`: Seamless conversion of any object into an exception or error.
  - `BaseExceptionOrNullX`: Added support for converting `null` values into structured exceptions with accurate type
    tracing.
  - `ThrowableX`: Declarative condition checks (`throwCheckedIf`) for cleaner business logic.
  - `NullableCheckedX` & `NullableUncheckedX`: Integrated null-safety validation with automatic **Type Promotion**.
- **Localization System**: Implemented structured multi-language support with mandatory `english` and optional `locale`
  fields.
- **Dynamic Formatting**: Optimized log generation using `List.join()` to ensure clean output without unnecessary empty
  lines.
- **Comprehensive Documentation**: Provided English and Korean READMEs with IDE-safe, runnable code examples.
- **Test Suite**: Developed full unit tests covering type promotion, message building, and error classification.

### Changed

- Refined `createMessage` logic to gracefully handle optional `locale` strings.
- Updated extension methods to preserve original `this` values, ensuring accurate type analysis in lower layers.
- Encapsulated internal implementations (`Generic...`) by restricting public exports via `index.dart`.

### Fixed

- Resolved an issue where missing `locale` strings caused unwanted blank lines in error logs.
- Fixed syntax errors in documentation examples by wrapping snippets in function blocks and ensuring explicit `null` for
  record fields.