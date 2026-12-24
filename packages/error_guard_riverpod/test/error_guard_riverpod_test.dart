import 'package:error_guard/error_guard.dart';
import 'package:error_guard_riverpod/error_guard_riverpod.dart';
import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

final class _AuthDomainException extends CustomCheckedException<String> {
  const _AuthDomainException({required super.value}) : super(prefix: 'Auth');
}

void main() {
  group('ErrorGuardProviderObserver', () {
    test(
      'routes CheckedException, UncheckedError, and unknown errors separately',
      () {
        final List<CheckedException<Object?>> checked = [];
        final List<UncheckedError<Object?>> unchecked = [];
        final List<Object> unknown = [];

        final container = ProviderContainer(
          observers: [
            ErrorGuardProviderObserver(
              onCheckedException: (_, ex, __) => checked.add(ex),
              onUncheckedError: (_, err, __) => unchecked.add(err),
              onUnknownError: (_, err, __) => unknown.add(err),
            ),
          ],
        );
        addTearDown(container.dispose);

        final checkedProvider = Provider<int>(
          (_) => throw const _AuthDomainException(value: 'expired'),
        );
        final uncheckedProvider = Provider<int>(
          (_) =>
              throw UncheckedError.create(
                value: -1,
                prefix: 'Invariant',
                stackTrace: StackTrace.current,
              ),
        );
        final unknownProvider = Provider<int>(
          (_) => throw const FormatException('raw'),
        );

        expect(
          () => container.read(checkedProvider),
          throwsA(
            isA<ProviderException>().having(
              (e) => e.exception,
              'exception',
              isA<_AuthDomainException>(),
            ),
          ),
        );
        expect(
          () => container.read(uncheckedProvider),
          throwsA(
            isA<ProviderException>().having(
              (e) => e.exception,
              'exception',
              isA<UncheckedError<int>>(),
            ),
          ),
        );
        expect(
          () => container.read(unknownProvider),
          throwsA(
            isA<ProviderException>().having(
              (e) => e.exception,
              'exception',
              isA<FormatException>(),
            ),
          ),
        );

        expect(checked, hasLength(1));
        expect(checked.single, isA<_AuthDomainException>());
        expect(unchecked, hasLength(1));
        expect(unchecked.single.prefix, equals('Invariant'));
        expect(unknown, hasLength(1));
        expect(unknown.single, isA<FormatException>());
      },
    );
  });

  group('ErrorGuardAsyncValueX', () {
    test('inspects checkedExceptionOrNull and uncheckedErrorOrNull', () {
      final checkedEx = CheckedException.create(
        value: 'bad',
        prefix: 'Validation',
        errorMessage: const ErrorMessage('Invalid input.'),
      );
      final AsyncValue<String> checkedAsync = AsyncError<String>(
        checkedEx,
        StackTrace.current,
      );

      expect(checkedAsync.hasCheckedException, isTrue);
      expect(checkedAsync.hasUncheckedError, isFalse);
      expect(checkedAsync.checkedExceptionOrNull, same(checkedEx));
      expect(checkedAsync.uncheckedErrorOrNull, isNull);

      final uncheckedErr = UncheckedError.create(
        value: 0,
        prefix: 'State',
        stackTrace: StackTrace.current,
      );
      final AsyncValue<String> uncheckedAsync = AsyncError<String>(
        uncheckedErr,
        StackTrace.current,
      );

      expect(uncheckedAsync.hasUncheckedError, isTrue);
      expect(uncheckedAsync.hasCheckedException, isFalse);
      expect(uncheckedAsync.uncheckedErrorOrNull, same(uncheckedErr));
    });

    test('whenGuarded branches cleanly across all 5 states', () {
      String describe(AsyncValue<int> value) => value.whenGuarded(
        data: (d) => 'data:$d',
        loading: () => 'loading',
        checkedException: (ex, _) => 'checked:${ex.prefix}',
        uncheckedError: (err, _) => 'unchecked:${err.prefix}',
        unknownError: (err, _) => 'unknown:${err.runtimeType}',
      );

      expect(describe(const AsyncData<int>(42)), equals('data:42'));
      expect(describe(const AsyncLoading<int>()), equals('loading'));
      expect(
        describe(
          AsyncError<int>(
            const _AuthDomainException(value: 'missing'),
            StackTrace.current,
          ),
        ),
        equals('checked:Auth'),
      );
      expect(
        describe(
          AsyncError<int>(
            UncheckedError.create(value: -1, prefix: 'Bug'),
            StackTrace.current,
          ),
        ),
        equals('unchecked:Bug'),
      );
      expect(
        describe(AsyncError<int>(StateError('raw'), StackTrace.current)),
        equals('unknown:StateError'),
      );
    });
  });
}
