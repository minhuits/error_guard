import 'package:bloc/bloc.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_bloc/error_guard_bloc.dart';

class AuthCubit extends Cubit<String?> with ErrorGuardBlocMixin<String?> {
  AuthCubit() : super(null);

  void login(String? token) {
    if (token == null || token.isEmpty) {
      addCheckedError(
        value: token,
        prefix: 'Auth',
        errorMessage: const ErrorMessage(
          'Token is required.',
          locale: '토큰이 필요합니다.',
        ),
      );
      return;
    }
    emit(token);
  }

  void brokenInvariant() {
    addUncheckedError(
      value: state,
      prefix: 'AuthState',
      errorMessage: const ErrorMessage('AuthCubit reached impossible state.'),
    );
  }
}

Future<void> main() async {
  Bloc.observer = ErrorGuardBlocObserver(
    onCheckedException: (bloc, ex, _) {
      print('[Checked in ${bloc.runtimeType}]\n$ex\nMap: ${ex.toMap()}\n');
    },
    onUncheckedError: (bloc, err, stackTrace) {
      print('[Unchecked FATAL in ${bloc.runtimeType}]\n$err\n');
    },
    onUnknownError: (bloc, err, _) {
      print('[Unknown in ${bloc.runtimeType}] $err');
    },
  );

  final cubit = AuthCubit();
  cubit.login(null);
  cubit.brokenInvariant();
  await cubit.close();
}
