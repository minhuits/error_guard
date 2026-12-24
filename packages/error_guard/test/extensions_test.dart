import 'package:error_guard/error_guard.dart';
import 'package:test/test.dart';

void main() {
  group('NullableErrorGuardX (Type Promotion)', () {
    test('throwCheckedIfNull throws CheckedException when null', () {
      String? name;
      expect(
        () => name.throwCheckedIfNull(prefix: 'Test'),
        throwsA(isA<CheckedException<String?>>()),
      );
    });

    test(
      'throwCheckedIfNull promotes nullable to non-nullable when non-null',
      () {
        String? name = 'Dart';
        final String promotedName = name.throwCheckedIfNull(prefix: 'Test');
        expect(promotedName, equals('Dart'));
      },
    );

    test('throwCheckedIfOrNull throws on null or matching condition', () {
      String? email = 'invalid-email';
      expect(
        () => email.throwCheckedIfOrNull(
          (v) => !v.contains('@'),
          prefix: 'Email',
        ),
        throwsA(isA<CheckedException<String>>()),
      );

      String? nullEmail;
      expect(
        () => nullEmail.throwCheckedIfOrNull((v) => v.isEmpty, prefix: 'Email'),
        throwsA(isA<CheckedException<String?>>()),
      );
    });

    test('throwUncheckedIfNull captures StackTrace', () {
      try {
        int? value;
        value.throwUncheckedIfNull(prefix: 'Critical');
        fail('Expected UncheckedError');
      } catch (e) {
        expect(e, isA<UncheckedError<int?>>());
        expect((e as UncheckedError<int?>).stackTrace, isNotNull);
      }
    });

    test(
      'throwUncheckedIfOrNull promotes valid value and throws on violation',
      () {
        int? count = 5;
        expect(
          count.throwUncheckedIfOrNull((v) => v <= 0, prefix: 'Count'),
          equals(5),
        );

        int? invalid = 0;
        expect(
          () => invalid.throwUncheckedIfOrNull((v) => v <= 0, prefix: 'Count'),
          throwsA(isA<UncheckedError<int>>()),
        );
      },
    );
  });

  group('ErrorGuardX (Conversion & Conditional Throwing)', () {
    test(
      'throwCheckedIf throws when condition is true and returns value otherwise',
      () {
        const score = 50;
        expect(
          () => score.throwCheckedIf((v) => v < 60, prefix: 'Grade'),
          throwsA(isA<CheckedException<int>>()),
        );

        const passScore = 80;
        expect(
          passScore.throwCheckedIf((v) => v < 60, prefix: 'Grade'),
          equals(80),
        );
      },
    );

    test('toCheckedException converts non-null and nullable values', () {
      final exception = 'Timeout'.toCheckedException(
        prefix: 'Conn',
        errorMessage: const ErrorMessage('Connection timeout'),
      );
      expect(exception.value, equals('Timeout'));
      expect(exception.prefix, equals('Conn'));

      String? nullValue;
      final nullException = nullValue.toCheckedException(
        prefix: 'User',
        errorMessage: const ErrorMessage('User not found'),
      );
      expect(nullException.value, isNull);
      expect(
        nullException.toString(),
        contains('value = null (Null as String?)'),
      );
    });

    test('toUncheckedError converts nullable value with StackTrace', () {
      int? criticalNull;
      final error = criticalNull.toUncheckedError(
        prefix: 'System',
        errorMessage: const ErrorMessage('Fatal null'),
      );

      expect(error.value, isNull);
      expect(error, isA<UncheckedError<int?>>());
      expect(error.stackTrace, isNotNull);
    });

    test('toDartException and throwDartExceptionIf work cleanly', () {
      final ex = 'abc'.toDartException(
        info: DartExceptionMessage.format,
        offset: 1,
      );
      expect(ex.prefix, equals('Format'));
      expect(ex.toMap()['offset'], equals(1));

      expect(
        () => 'abc'.throwDartExceptionIf(
          (v) => int.tryParse(v) == null,
          info: DartExceptionMessage.format,
          offset: 0,
        ),
        throwsA(isA<CheckedException<String>>()),
      );

      expect(
        '42'.throwDartExceptionIf(
          (v) => int.tryParse(v) == null,
          info: DartExceptionMessage.format,
        ),
        equals('42'),
      );
    });

    test('toDartError and throwDartErrorIf work cleanly', () {
      final err = 100.toDartError(
        info: DartErrorMessage.outOfRange,
        start: 0,
        end: 10,
      );
      expect(err.prefix, equals('Range'));
      expect(err.stackTrace, isNotNull);
      expect(err.toMap()['end'], equals(10));

      expect(
        () => 100.throwDartErrorIf(
          (v) => v > 10,
          info: DartErrorMessage.outOfRange,
          start: 0,
          end: 10,
        ),
        throwsA(isA<UncheckedError<int>>()),
      );
    });
  });

  group('FutureErrorGuardX & FutureNullableErrorGuardX', () {
    test('throwCheckedIfNull promotes Future<T?> to Future<T>', () async {
      final Future<String?> validFuture = Future<String?>.value('hello');
      final String result = await validFuture.throwCheckedIfNull(
        prefix: 'Async',
      );
      expect(result, equals('hello'));

      final Future<String?> nullFuture = Future<String?>.value(null);
      await expectLater(
        nullFuture.throwCheckedIfNull(prefix: 'Async'),
        throwsA(isA<CheckedException<String?>>()),
      );
    });

    test('throwCheckedIfOrNull validates resolved non-null value', () async {
      final Future<String?> validFuture = Future<String?>.value('a@b.com');
      final String email = await validFuture.throwCheckedIfOrNull(
        (v) => !v.contains('@'),
        prefix: 'Email',
      );
      expect(email, equals('a@b.com'));

      final Future<String?> invalidFuture = Future<String?>.value('invalid');
      await expectLater(
        invalidFuture.throwCheckedIfOrNull(
          (v) => !v.contains('@'),
          prefix: 'Email',
        ),
        throwsA(isA<CheckedException<String>>()),
      );
    });

    test(
      'throwUncheckedIfNull and throwUncheckedIfOrNull throw UncheckedError',
      () async {
        final Future<int?> nullFuture = Future<int?>.value(null);
        await expectLater(
          nullFuture.throwUncheckedIfNull(prefix: 'Config'),
          throwsA(isA<UncheckedError<int?>>()),
        );

        final Future<int?> negativeFuture = Future<int?>.value(-1);
        await expectLater(
          negativeFuture.throwUncheckedIfOrNull(
            (v) => v < 0,
            prefix: 'Config',
          ),
          throwsA(isA<UncheckedError<int>>()),
        );
      },
    );

    test(
      'FutureErrorGuardX throwCheckedIf and throwDartErrorIf work on Future<T>',
      () async {
        final Future<int> ok = Future<int>.value(200);
        expect(
          await ok.throwCheckedIf((code) => code >= 400, prefix: 'Http'),
          equals(200),
        );

        final Future<int> bad = Future<int>.value(500);
        await expectLater(
          bad.throwCheckedIf((code) => code >= 400, prefix: 'Http'),
          throwsA(isA<CheckedException<int>>()),
        );

        final Future<int> badIndex = Future<int>.value(-1);
        await expectLater(
          badIndex.throwDartErrorIf(
            (i) => i < 0,
            info: DartErrorMessage.outOfIndex,
            start: 0,
            end: 3,
            length: 4,
          ),
          throwsA(isA<UncheckedError<int>>()),
        );
      },
    );
  });
}
