import 'package:error_guard/error_guard.dart';
import 'package:error_guard_fpdart/error_guard_fpdart.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

final class _PaymentException extends CustomCheckedException<int> {
  const _PaymentException({required super.value, super.message})
      : super(prefix: 'Payment');
}

final class _FatalConfigError extends CustomUncheckedError<String> {
  const _FatalConfigError({required super.value, super.stackTrace})
      : super(prefix: 'Config');
}

void main() {
  group('FpGuardX & NullableFpGuardX', () {
    test('toEitherIfNull promotes nullable value or returns Left', () {
      const String? missing = null;
      final missingResult = missing.toEitherIfNull(
        prefix: 'User',
        errorMessage: const ErrorMessage('User ID is required.'),
      );
      expect(missingResult.isLeft(), isTrue);
      missingResult.match((ex) {
        expect(ex.prefix, equals('User'));
        expect(ex.value, isNull);
        expect(ex.message.english, equals('User ID is required.'));
      }, (_) => fail('Expected Left'));

      String? present = 'u_123';
      final GuardEither<String?, String> presentResult = present.toEitherIfNull(
        prefix: 'User',
      );
      expect(
        presentResult,
        equals(const Right<CheckedException<String?>, String>('u_123')),
      );
    });

    test(
      'toEitherIfOrNull validates null and condition with type promotion',
      () {
        String? badEmail = 'not-an-email';
        final result = badEmail.toEitherIfOrNull(
          (v) => !v.contains('@'),
          prefix: 'Validation',
          errorMessage: const ErrorMessage('Invalid email format.'),
        );
        expect(result.isLeft(), isTrue);

        String? goodEmail = 'dev@example.com';
        final ok = goodEmail.toEitherIfOrNull(
          (v) => !v.contains('@'),
          prefix: 'Validation',
        );
        expect(ok.getOrElse((_) => ''), equals('dev@example.com'));
      },
    );

    test('toEitherIf, toDartEitherIf, and toLeftChecked work cleanly', () {
      final ageRes = 15.toEitherIf(
        (v) => v < 19,
        prefix: 'Auth',
        errorMessage: const ErrorMessage('Adult only.'),
      );
      expect(ageRes.isLeft(), isTrue);

      final dartExRes = 'abc'.toDartEitherIf(
        (v) => int.tryParse(v) == null,
        info: DartExceptionMessage.format,
        offset: 0,
      );
      dartExRes.match((ex) {
        expect(ex.prefix, equals('Format'));
        expect(ex.toMap()['offset'], equals(0));
      }, (_) => fail('Expected Left'));

      final GuardEither<String, int> left = 'err'.toLeftChecked(
        prefix: 'Custom',
        errorMessage: const ErrorMessage('Failed'),
      );
      expect(left.isLeft(), isTrue);
    });

    test(
      'toTaskEitherIfNull and toTaskEitherIfOrNull execute asynchronously',
      () async {
        String? emptyName = '';
        final task = emptyName
            .toTaskEitherIfOrNull(
              (v) => v.isEmpty,
              prefix: 'Profile',
              errorMessage: const ErrorMessage('Name cannot be empty.'),
            )
            .map((name) => 'Hello, $name');

        final res = await task.run();
        expect(res.isLeft(), isTrue);

        String? validName = 'Minho';
        final ok = await validName
            .toTaskEitherIfOrNull((v) => v.isEmpty, prefix: 'Profile')
            .map((name) => 'Hello, $name')
            .run();
        expect(ok.getOrElse((_) => ''), equals('Hello, Minho'));
      },
    );
  });

  group('OptionGuardX, EitherGuardX, TaskEitherGuardX', () {
    test('Option.toGuardEither converts Some to Right and None to Left', () {
      const Option<int> some = Some(42);
      final ok = some.toGuardEither(prefix: 'Lookup');
      expect(ok.getOrElse((_) => 0), equals(42));

      const Option<int> none = None();
      final missing = none.toGuardEither(
        prefix: 'Lookup',
        errorMessage: const ErrorMessage('Item not found.'),
      );
      expect(missing.isLeft(), isTrue);
    });

    test(
      'EitherGuardX.guardIf and TaskEitherGuardX.guardIf chain validations',
      () async {
        final GuardResult<int> result =
            Right<CheckedException<Object?>, int>(10).guardIf(
          (v) => v < 20,
          prefix: 'Limit',
          errorMessage: const ErrorMessage('Value must be at least 20.'),
        );
        expect(result.isLeft(), isTrue);

        final GuardTask<int> task =
            TaskEither<CheckedException<Object?>, int>.of(25)
                .guardIf((v) => v < 20, prefix: 'Limit');
        final taskRes = await task.run();
        expect(taskRes.getOrElse((_) => 0), equals(25));
      },
    );
  });

  group('FpErrorGuard & FutureFpGuardX (Checked vs Unchecked boundary)', () {
    test(
      'FpErrorGuard.run catches CheckedException and Exception, rethrows Error',
      () {
        // 1. Success
        final ok = FpErrorGuard.run(() => int.parse('123'), prefix: 'Parse');
        expect(ok.getOrElse((_) => 0), equals(123));

        // 2. CheckedException passes through directly
        final checked = FpErrorGuard.run<int>(
          () => 1.throwCheckedIf((_) => true, prefix: 'Domain'),
          prefix: 'Fallback',
        );
        checked.match(
          (ex) => expect(ex.prefix, equals('Domain')),
          (_) => fail('Expected Left'),
        );

        // 3. Standard Exception is wrapped with cause
        final wrapped = FpErrorGuard.run(
          () => int.parse('abc'),
          prefix: 'Parse',
          errorMessage: const ErrorMessage('Invalid integer.'),
        );
        wrapped.match((ex) {
          expect(ex.prefix, equals('Parse'));
          expect(ex.cause, isA<FormatException>());
        }, (_) => fail('Expected Left'));

        // 4. Error / UncheckedError MUST NOT be swallowed
        expect(
          () => FpErrorGuard.run<int>(
            () => throw UncheckedError.dartCore(
                value: -1, info: DartErrorMessage.argument),
            prefix: 'Safe',
          ),
          throwsA(isA<UncheckedError<Object?>>()),
        );
      },
    );

    test(
        'FpErrorGuard.runAsync and Future.toGuardTaskEither respect Checked/Unchecked boundary',
        () async {
      final ok =
          await Future<int>.value(7).toGuardTaskEither(prefix: 'Async').run();
      expect(ok.getOrElse((_) => 0), equals(7));

      final wrapped = await FpErrorGuard.runAsync<int>(
        () async => int.parse('nope'),
        prefix: 'AsyncParse',
        errorMessage: const ErrorMessage('Failed to parse asynchronously.'),
      ).run();
      wrapped.match((ex) {
        expect(ex.prefix, equals('AsyncParse'));
        expect(ex.cause, isA<FormatException>());
      }, (_) => fail('Expected Left'));

      await expectLater(
        FpErrorGuard.runAsync<int>(
          () async => throw StateError('programmer bug'),
          prefix: 'Async',
        ).run(),
        throwsA(isA<StateError>()),
      );
    });

    test(
        'FpErrorGuard preserves CustomCheckedException and propagates CustomUncheckedError',
        () {
      final result = FpErrorGuard.run<int>(
        () => throw const _PaymentException(
          value: 5000,
          message: ErrorMessage('Insufficient funds.'),
        ),
        prefix: 'Fallback',
      );

      result.match(
        (ex) {
          expect(ex, isA<_PaymentException>());
          expect(ex.prefix, equals('Payment'));
        },
        (_) => fail('Expected Left'),
      );

      expect(
        () => FpErrorGuard.run<int>(
          () => throw _FatalConfigError(
            value: 'API_KEY',
            stackTrace: StackTrace.current,
          ),
          prefix: 'Fallback',
        ),
        throwsA(isA<_FatalConfigError>()),
      );
    });
  });

  group('CustomCheckedException Typedefs & Extensions', () {
    test('CustomCheckedExceptionFpX creates Left and TaskEither.left',
        () async {
      const ex = _PaymentException(
        value: 1000,
        message: ErrorMessage('Declined.'),
      );

      final CustomGuardEither<_PaymentException, String> left =
          ex.toLeft<String>();
      expect(left.isLeft(), isTrue);

      final CustomGuardTaskEither<_PaymentException, String> taskLeft =
          ex.toTaskLeft<String>();
      final res = await taskLeft.run();
      res.match(
        (e) => expect(e, same(ex)),
        (_) => fail('Expected Left'),
      );
    });

    test('toCustomEitherIf / toCustomTaskEitherIf preserve concrete type',
        () async {
      final CustomGuardEither<_PaymentException, int> res =
          0.toCustomEitherIf<_PaymentException>(
        (amount) => amount <= 0,
        (amount) => _PaymentException(value: amount),
      );
      res.match(
        (e) => expect(e.value, equals(0)),
        (_) => fail('Expected Left'),
      );

      final ok = await 500
          .toCustomTaskEitherIf<_PaymentException>(
            (amount) => amount <= 0,
            (amount) => _PaymentException(value: amount),
          )
          .run();
      expect(ok.getOrElse((_) => 0), equals(500));
    });

    test(
        'toCustomEitherIfNull / toCustomEitherIfOrNull promote nullable values',
        () async {
      const int? missing = null;
      final CustomGuardEither<_PaymentException, int> missingRes =
          missing.toCustomEitherIfNull(
        () => const _PaymentException(value: 0),
      );
      expect(missingRes.isLeft(), isTrue);

      int? valid = 100;
      final CustomGuardEither<_PaymentException, int> okRes =
          valid.toCustomEitherIfOrNull(
        (v) => v <= 0,
        (v) => _PaymentException(value: v ?? 0),
      );
      expect(okRes.getOrElse((_) => 0), equals(100));

      final taskRes = await missing
          .toCustomTaskEitherIfNull(() => const _PaymentException(value: 0))
          .run();
      expect(taskRes.isLeft(), isTrue);

      final taskOrNullRes = await valid
          .toCustomTaskEitherIfOrNull(
            (v) => v > 50,
            (v) => _PaymentException(value: v ?? 0),
          )
          .run();
      expect(taskOrNullRes.isLeft(), isTrue);
    });

    test('Option.toCustomGuardEither / toCustomGuardTaskEither work cleanly',
        () async {
      const Option<int> none = None();
      final res = none.toCustomGuardEither(
        () => const _PaymentException(value: 0),
      );
      expect(res.isLeft(), isTrue);

      const Option<int> some = Some(42);
      final taskRes = await some
          .toCustomGuardTaskEither(() => const _PaymentException(value: 0))
          .run();
      expect(taskRes.getOrElse((_) => 0), equals(42));
    });
  });
}
