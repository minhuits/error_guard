import 'package:bloc/bloc.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';
import 'package:test/test.dart';

class _CounterCubit extends Cubit<int> with ErrorGuardBlocMixin<int> {
  _CounterCubit() : super(0);

  void triggerChecked() {
    addCheckedError(
      value: state,
      prefix: 'Validation',
      errorMessage: const ErrorMessage('Counter limit reached.'),
    );
  }

  void triggerUnchecked() {
    addUncheckedError(
      value: state,
      prefix: 'Invariant',
      errorMessage: const ErrorMessage('Corrupted counter state.'),
    );
  }

  void triggerDartCore() {
    addDartException(
      value: 'abc',
      info: DartExceptionMessage.format,
      offset: 1,
    );
    addDartError(
      value: -1,
      info: DartErrorMessage.outOfRange,
      start: 0,
      end: 10,
    );
  }

  void triggerCustomChecked() {
    addError(const _AuthDomainException(value: 'expired', statusCode: 401));
  }

  void triggerUnknown() {
    addError(const FormatException('raw format error'));
  }
}

final class _AuthDomainException extends CustomCheckedException<String> {
  final int statusCode;

  const _AuthDomainException({
    required super.value,
    required this.statusCode,
  }) : super(prefix: 'Auth');
}

class _RecordingDelegateObserver extends BlocObserver {
  int created = 0;
  int closed = 0;
  int errors = 0;

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    created++;
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    errors++;
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    closed++;
  }
}

class _MixinAppObserver extends BlocObserver with ErrorGuardBlocObserverMixin {
  final List<CheckedException<Object?>> checked = [];
  final List<UncheckedError<Object?>> unchecked = [];
  final List<Object> unknown = [];

  @override
  void onCheckedException(
    BlocBase<dynamic> bloc,
    CheckedException<Object?> exception,
    StackTrace stackTrace,
  ) {
    checked.add(exception);
  }

  @override
  void onUncheckedError(
    BlocBase<dynamic> bloc,
    UncheckedError<Object?> error,
    StackTrace stackTrace,
  ) {
    unchecked.add(error);
  }

  @override
  void onUnknownError(
    BlocBase<dynamic> bloc,
    Object error,
    StackTrace stackTrace,
  ) {
    unknown.add(error);
  }
}

void main() {
  group('ErrorGuardBlocObserver', () {
    test(
        'routes CheckedException, UncheckedError, and unknown errors separately',
        () async {
      final List<CheckedException<Object?>> checked = [];
      final List<UncheckedError<Object?>> unchecked = [];
      final List<Object> unknown = [];
      final delegate = _RecordingDelegateObserver();

      Bloc.observer = ErrorGuardBlocObserver(
        onCheckedException: (_, ex, __) => checked.add(ex),
        onUncheckedError: (_, err, __) => unchecked.add(err),
        onUnknownError: (_, err, __) => unknown.add(err),
        delegate: delegate,
      );

      final cubit = _CounterCubit();
      cubit.triggerChecked();
      cubit.triggerCustomChecked();
      cubit.triggerUnchecked();
      cubit.triggerUnknown();
      await cubit.close();

      expect(checked, hasLength(2));
      expect(checked.first.prefix, equals('Validation'));
      expect(checked.last, isA<_AuthDomainException>());

      expect(unchecked, hasLength(1));
      expect(unchecked.single.prefix, equals('Invariant'));
      expect(unchecked.single.stackTrace, isNotNull);

      expect(unknown, hasLength(1));
      expect(unknown.single, isA<FormatException>());

      expect(delegate.created, equals(1));
      expect(delegate.errors, equals(4));
      expect(delegate.closed, equals(1));
    });

    test('supports addDartException and addDartError helpers', () async {
      final List<CheckedException<Object?>> checked = [];
      final List<UncheckedError<Object?>> unchecked = [];

      Bloc.observer = ErrorGuardBlocObserver(
        onCheckedException: (_, ex, __) => checked.add(ex),
        onUncheckedError: (_, err, __) => unchecked.add(err),
      );

      final cubit = _CounterCubit();
      cubit.triggerDartCore();
      await cubit.close();

      expect(checked.single.prefix, equals('Format'));
      expect(checked.single.toMap()['offset'], equals(1));

      expect(unchecked.single.prefix, equals('Range'));
      expect(unchecked.single.toMap()['end'], equals(10));
    });
  });

  group('ErrorGuardBlocObserverMixin', () {
    test('routes errors when mixed into an existing BlocObserver', () async {
      final observer = _MixinAppObserver();
      Bloc.observer = observer;

      final cubit = _CounterCubit();
      cubit.triggerChecked();
      cubit.triggerUnchecked();
      cubit.triggerUnknown();
      await cubit.close();

      expect(observer.checked, hasLength(1));
      expect(observer.unchecked, hasLength(1));
      expect(observer.unknown, hasLength(1));
    });
  });
}
