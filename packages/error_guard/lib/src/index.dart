// ---------------------------------------------------------------------------
// Error Guard - Public API Entry Point
// ---------------------------------------------------------------------------
//
// Exports the core exception/error hierarchy, dart:core templates,
// synchronous/asynchronous extensions, and null-safe ErrorMessage types.
// ---------------------------------------------------------------------------

export 'error_base_exception.dart'
    show
        CheckedException,
        CustomCheckedException,
        CustomUncheckedError,
        DartErrorMessage,
        DartExceptionMessage,
        ErrorGuardX,
        ErrorMessage,
        FutureErrorGuardX,
        FutureNullableErrorGuardX,
        GenericCheckedException,
        GenericUncheckedError,
        Messages,
        MessagesX,
        NullableErrorGuardX,
        UncheckedError;
