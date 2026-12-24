import 'package:error_guard/error_guard.dart';
import 'package:error_guard_riverpod/error_guard_riverpod.dart';
import 'package:riverpod/riverpod.dart';

final userNameProvider = FutureProvider<String>((ref) async {
  const String? rawName = null;
  return rawName.throwCheckedIfNull(
    prefix: 'User',
    errorMessage: const ErrorMessage(
      'User profile not found.',
      locale: '사용자 정보를 찾을 수 없습니다.',
    ),
  );
});

Future<void> main() async {
  final container = ProviderContainer(
    observers: [
      ErrorGuardProviderObserver(
        onCheckedException: (context, ex, _) {
          print(
            '[Checked in ${context.provider.name ?? context.provider.runtimeType}]\n$ex\n',
          );
        },
        onUncheckedError: (context, err, _) {
          print(
            '[FATAL in ${context.provider.name ?? context.provider.runtimeType}]\n$err\n',
          );
        },
      ),
    ],
  );

  try {
    await container.read(userNameProvider.future);
  } catch (_) {}

  final AsyncValue<String> state = container.read(userNameProvider);
  final String uiMessage = state.whenGuarded(
    data: (name) => 'Welcome, $name',
    loading: () => 'Loading...',
    checkedException: (ex, _) => ex.message.localizedOrEnglish,
    uncheckedError: (err, _) => 'Unexpected error: ${err.prefix}',
    unknownError: (err, _) => 'Unknown error: $err',
  );
  print('UI Message: $uiMessage');

  container.dispose();
}
