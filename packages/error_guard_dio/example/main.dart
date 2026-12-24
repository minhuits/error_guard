import 'package:dio/dio.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_dio/error_guard_dio.dart';

Future<void> main() async {
  final dio = Dio()
    ..interceptors.add(
      ErrorGuardDioInterceptor(
        prefix: 'Http',
        onGuardException: (ex) {
          print('[Interceptor Logged]\n$ex\nMap: ${ex.toMap()}\n');
        },
      ),
    );

  try {
    final String body = await dio
        .get<String>('https://invalid.example.test/users')
        .guardDioData(
          prefix: 'UsersApi',
          errorMessage: const ErrorMessage(
            'Failed to load users.',
            locale: '사용자 목록을 불러오지 못했습니다.',
          ),
        );
    print(body);
  } on DioGuardException catch (ex) {
    print('[Caught DioGuardException]\n$ex');
  }
}
