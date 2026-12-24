import 'package:error_guard/error_guard.dart';
import 'package:test/test.dart';

enum _AuthErrorCode { tokenExpired, invalidCredentials }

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
        errorMessage: ErrorMessage('Failed to decode JSON.'),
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
        errorMessage: ErrorMessage('Parse failed', locale: '파싱 실패'),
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
        errorMessage: ErrorMessage('Negative count'),
        stackTrace: trace,
      );

      final map = error.toMap();
      expect(map['kind'], equals('Error'));
      expect(map['prefix'], equals('Invariant'));
      expect(map['value'], equals(-1));
      expect(map['stackTrace'], equals(trace.toString()));
      expect(map.containsKey('cause'), isFalse);
    });
  });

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
    });

    test('toCheckedException converts non-null and nullable values', () {
      final exception = 'Timeout'.toCheckedException(
        prefix: 'Conn',
        errorMessage: ErrorMessage('Connection timeout'),
      );
      expect(exception.value, equals('Timeout'));
      expect(exception.prefix, equals('Conn'));

      String? nullValue;
      final nullException = nullValue.toCheckedException(
        prefix: 'User',
        errorMessage: ErrorMessage('User not found'),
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
        errorMessage: ErrorMessage('Fatal null'),
      );

      expect(error.value, isNull);
      expect(error, isA<UncheckedError<int?>>());
      expect(error.stackTrace, isNotNull);
    });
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
        errorMessage: ErrorMessage('New message'),
        // ignore: deprecated_member_use, deprecated_member_use_from_same_package
        message: (english: 'Old message', locale: null),
      );

      expect(ex.message.english, equals('New message'));
    });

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
}
