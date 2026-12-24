import 'package:error_guard/error_guard.dart';
import 'package:test/test.dart';

enum _AuthErrorCode { tokenExpired, invalidCredentials }

final class _AuthDomainException extends CustomCheckedException<String> {
  final int statusCode;

  const _AuthDomainException({
    required super.value,
    required this.statusCode,
    super.message,
  }) : super(prefix: 'Auth');

  @override
  Map<String, Object?> toMap() => {...super.toMap(), 'statusCode': statusCode};
}

final class _InvariantDomainError extends CustomUncheckedError<int> {
  final String invariantName;

  const _InvariantDomainError({
    required super.value,
    required this.invariantName,
    super.message,
    super.stackTrace,
  }) : super(prefix: 'Invariant');

  @override
  Map<String, Object?> toMap() => {
        ...super.toMap(),
        'invariantName': invariantName,
      };
}

void main() {
  group('BaseException & createMessage', () {
    test('formats default message when both english and locale are empty', () {
      const exception = GenericCheckedException<String?>(
        value: null,
        prefix: 'Auth',
      );

      expect(
        exception.toString(),
        equals('Auth: Failed to parse null (Null as String?)'),
      );
    });

    test('formats structured output with both english and locale messages', () {
      const exception = GenericCheckedException<int>(
        value: 404,
        prefix: 'Network',
        message: ErrorMessage('Not Found', locale: '찾을 수 없음'),
      );

      final output = exception.toString();
      expect(output, contains('NetworkException: value = 404 (int)'));
      expect(output, contains('[English] Not Found'));
      expect(output, contains('[Locale] 찾을 수 없음'));
    });

    test('omits [Locale] line when locale is omitted', () {
      const exception = GenericCheckedException<int>(
        value: 500,
        prefix: 'Server',
        message: ErrorMessage('Internal Error'),
      );

      final output = exception.toString();
      expect(output, contains('[English] Internal Error'));
      expect(output, isNot(contains('[Locale]')));
    });

    test('omits [English] line when only locale is provided', () {
      const exception = GenericCheckedException<String>(
        value: 'bad',
        prefix: 'Validation',
        message: ErrorMessage('', locale: '유효하지 않은 입력입니다.'),
      );

      final output = exception.toString();
      expect(output, isNot(contains('[English]')));
      expect(output, contains('[Locale] 유효하지 않은 입력입니다.'));
    });

    test('includes [Cause] line when cause is provided', () {
      final original = FormatException('unexpected token');
      final exception = CheckedException.create(
        value: '{bad}',
        prefix: 'Json',
        errorMessage: const ErrorMessage('Failed to decode JSON.'),
        cause: original,
      );

      final output = exception.toString();
      expect(output, contains('[English] Failed to decode JSON.'));
      expect(output, contains('[Cause] FormatException: unexpected token'));
      expect(exception.cause, same(original));
    });

    test('toMap returns structured metadata for CheckedException', () {
      final cause = FormatException('bad int');
      final exception = CheckedException<String?>.create(
        value: null,
        prefix: 'Parsing',
        errorMessage: const ErrorMessage('Parse failed', locale: '파싱 실패'),
        cause: cause,
      );

      final map = exception.toMap();
      expect(map['kind'], equals('Exception'));
      expect(map['prefix'], equals('Parsing'));
      expect(map['value'], isNull);
      expect(map['expectedType'], equals('String?'));
      expect(map['runtimeType'], equals('Null'));
      expect(
        map['message'],
        equals({'english': 'Parse failed', 'locale': '파싱 실패'}),
      );
      expect(map['cause'], equals(cause.toString()));
    });

    test(
      'toMap returns structured metadata including stackTrace for UncheckedError',
      () {
        final trace = StackTrace.current;
        final error = UncheckedError<int>.create(
          value: -1,
          prefix: 'Invariant',
          errorMessage: const ErrorMessage('Negative count'),
          stackTrace: trace,
        );

        final map = error.toMap();
        expect(map['kind'], equals('Error'));
        expect(map['prefix'], equals('Invariant'));
        expect(map['value'], equals(-1));
        expect(map['stackTrace'], equals(trace.toString()));
        expect(map.containsKey('cause'), isFalse);
      },
    );
  });

  group('ErrorMessage & Legacy Messages Backwards Compatibility', () {
    test('normalizes null, empty, and whitespace-only locale to null', () {
      const nullLocale = ErrorMessage('Error');
      const emptyLocale = ErrorMessage('Error', locale: '');
      const blankLocale = ErrorMessage('Error', locale: '   ');
      const validLocale = ErrorMessage('Error', locale: '  오류 발생  ');

      expect(nullLocale.normalizedLocale, isNull);
      expect(nullLocale.hasLocale, isFalse);
      expect(nullLocale.localizedOrEnglish, equals('Error'));

      expect(emptyLocale.normalizedLocale, isNull);
      expect(blankLocale.normalizedLocale, isNull);
      expect(nullLocale, equals(blankLocale));
      expect(nullLocale.hashCode, equals(blankLocale.hashCode));

      expect(validLocale.normalizedLocale, equals('오류 발생'));
      expect(validLocale.hasLocale, isTrue);
      expect(validLocale.localizedOrEnglish, equals('오류 발생'));
    });

    test(
      'legacy message record parameter automatically becomes ErrorMessage',
      () {
        final ex = 'uid'.toCheckedException(
          prefix: 'User',
          // ignore: deprecated_member_use, deprecated_member_use_from_same_package
          message: (english: 'User not found.', locale: '   '),
        );

        expect(ex.message, isA<ErrorMessage>());
        expect(ex.message.english, equals('User not found.'));
        expect(ex.message.normalizedLocale, isNull);
        expect(ex.message.localizedOrEnglish, equals('User not found.'));
        expect(ex.toString(), isNot(contains('[Locale]')));
        expect((ex.toMap()['message'] as Map)['locale'], isNull);
      },
    );

    test(
      'errorMessage takes precedence when both errorMessage and message are given',
      () {
        final ex = 'uid'.toCheckedException(
          prefix: 'User',
          errorMessage: const ErrorMessage('New message'),
          // ignore: deprecated_member_use, deprecated_member_use_from_same_package
          message: (english: 'Old message', locale: null),
        );

        expect(ex.message.english, equals('New message'));
      },
    );

    test('supports non-String Object? locale such as enum error codes', () {
      const msg = ErrorMessage(
        'Session token expired.',
        locale: _AuthErrorCode.tokenExpired,
      );

      expect(msg.locale, equals(_AuthErrorCode.tokenExpired));
      expect(msg.hasLocale, isTrue);
      expect(msg.normalizedLocale, equals('_AuthErrorCode.tokenExpired'));
      expect(msg.localizedOrEnglish, equals('_AuthErrorCode.tokenExpired'));
      expect(
        msg,
        isNot(
          equals(
            const ErrorMessage(
              'Session token expired.',
              locale: _AuthErrorCode.invalidCredentials,
            ),
          ),
        ),
      );

      final ex = 'tok'.toCheckedException(prefix: 'Auth', errorMessage: msg);
      expect(ex.message.locale, equals(_AuthErrorCode.tokenExpired));
      expect(
        (ex.toMap()['message'] as Map)['locale'],
        equals('_AuthErrorCode.tokenExpired'),
      );
    });
  });

  group('Dart Core Factories', () {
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

    test('UncheckedError.dartCore creates ArgumentError with name metadata',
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
    });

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
      },
    );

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

  group('CustomCheckedException & CustomUncheckedError', () {
    test('supports custom CheckedException subclass and exhaustive switch', () {
      const CheckedException<String> ex = _AuthDomainException(
        value: 'expired_token',
        statusCode: 401,
        message: ErrorMessage('Token expired.', locale: '토큰이 만료되었습니다.'),
      );

      final String label = switch (ex) {
        GenericCheckedException<String>() => 'generic',
        CustomCheckedException<String>() => 'custom:${ex.prefix}',
      };

      expect(label, equals('custom:Auth'));
      expect(ex, isA<_AuthDomainException>());
      expect(
        ex.toString(),
        contains('AuthException: value = expired_token (String)'),
      );
      expect(ex.toString(), contains('[Locale] 토큰이 만료되었습니다.'));
      expect(ex.toMap()['statusCode'], equals(401));
    });

    test('supports custom UncheckedError subclass and exhaustive switch', () {
      final UncheckedError<int> err = _InvariantDomainError(
        value: -1,
        invariantName: 'nonNegativeBalance',
        message: const ErrorMessage('Balance cannot be negative.'),
        stackTrace: StackTrace.current,
      );

      final String label = switch (err) {
        GenericUncheckedError<int>() => 'generic',
        CustomUncheckedError<int>() => 'custom:${err.prefix}',
      };

      expect(label, equals('custom:Invariant'));
      expect(err, isA<_InvariantDomainError>());
      expect(err.stackTrace, isNotNull);
      expect(err.toMap()['invariantName'], equals('nonNegativeBalance'));
    });
  });
}
