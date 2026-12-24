part of 'fp_error_guard.dart';

/// An [Either] whose failure side is a typed [CheckedException] carrying [T].
typedef GuardEither<T, R> = Either<CheckedException<T>, R>;

/// A [TaskEither] whose failure side is a typed [CheckedException] carrying [T].
typedef GuardTaskEither<T, R> = TaskEither<CheckedException<T>, R>;

/// An [Either] whose failure side accepts any [CheckedException] for seamless
/// `flatMap` composition across heterogeneous validation steps.
typedef GuardResult<R> = Either<CheckedException<Object?>, R>;

/// A [TaskEither] whose failure side accepts any [CheckedException] for
/// seamless async `flatMap` composition.
typedef GuardTask<R> = TaskEither<CheckedException<Object?>, R>;

/// An [Either] whose failure side is a concrete [CustomCheckedException] type
/// [E].
typedef CustomGuardEither<E extends CustomCheckedException<Object?>, R>
    = Either<E, R>;

/// A [TaskEither] whose failure side is a concrete [CustomCheckedException]
/// type [E].
typedef CustomGuardTaskEither<E extends CustomCheckedException<Object?>, R>
    = TaskEither<E, R>;

/// An [Either] whose failure side accepts any [CustomCheckedException].
typedef CustomGuardResult<R> = Either<CustomCheckedException<Object?>, R>;

/// A [TaskEither] whose failure side accepts any [CustomCheckedException].
typedef CustomGuardTask<R> = TaskEither<CustomCheckedException<Object?>, R>;
