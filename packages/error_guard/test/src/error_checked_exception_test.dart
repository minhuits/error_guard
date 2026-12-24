import 'package:error_guard/error_guard.dart';
import 'package:test/test.dart';

void main() {
  group('Dart Core Factories & Dot Shorthands', () {
    test('CheckedException.dartCore creates FormatException with offset', () {
      final ex = CheckedException.dartCore(
        value: '2026-99-99',
        info: DartExceptionMessage.format,
        locale: '잘못된 날짜 형식입니다.',
        offset: 5,
      );

      expect(ex, isA<GenericCheckedException<String>>());
      expect(ex.prefix, equals('Format'));
      expect(
        ex.toString(),
        contains('FormatException: value = 2026-99-99 (String)'),
      );
      expect(ex.toString(), contains('(at offset 5)'));
      expect(ex.toString(), contains('[Locale] 잘못된 날짜 형식입니다.'));
      expect(ex.toMap()['offset'], equals(5));
    });

    test(
      'UncheckedError.dartCore creates ArgumentError with name metadata',
      () {
        final err = UncheckedError.dartCore(
          value: -10,
          info: DartErrorMessage.argument,
          name: 'timeoutMs',
          stackTrace: StackTrace.current,
        );

        expect(err, isA<GenericUncheckedError<int>>());
        expect(err.prefix, equals('Argument'));
        expect(err.toString(), contains('ArgumentError: value = -10 (int)'));
        expect(err.toString(), contains('(Argument: timeoutMs)'));
        expect(err.toMap()['name'], equals('timeoutMs'));
      },
    );

    test(
        'UncheckedError.dartCore creates IndexError with range and length metadata',
        () {
      final err = UncheckedError.dartCore(
        value: 10,
        info: DartErrorMessage.outOfIndex,
        name: 'items',
        start: 0,
        end: 4,
        length: 5,
      );

      final output = err.toString();
      expect(output, contains('IndexError: value = 10 (int)'));
      expect(
        output,
        contains('(Range: name: items, start: 0, end: 4, length: 5)'),
      );

      final map = err.toMap();
      expect(map['name'], equals('items'));
      expect(map['start'], equals(0));
      expect(map['end'], equals(4));
      expect(map['length'], equals(5));
    });

    test('UncheckedError.dartCore supports parallelWait', () {
      final cause = StateError('worker 2 failed');
      final err = UncheckedError.dartCore(
        value: const ['task1', 'task2'],
        info: DartErrorMessage.parallelWait,
        cause: cause,
      );

      expect(err.prefix, equals('ParallelWait'));
      expect(err.toString(), contains('ParallelWaitError'));
      expect(err.toString(), contains('[Cause] Bad state: worker 2 failed'));
    });
  });

  group('ErrorGuardX Dart Core Extension Helpers', () {
    test(
      'toDartException and throwDartExceptionIf work with dot shorthands',
      () {
        final ex =
            'abc'.toDartException(info: DartExceptionMessage.format, offset: 1);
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
      },
    );

    test('toDartError and throwDartErrorIf work with dot shorthands', () {
      final err =
          100.toDartError(info: DartErrorMessage.outOfRange, start: 0, end: 10);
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
          negativeFuture.throwUncheckedIfOrNull((v) => v < 0, prefix: 'Config'),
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
