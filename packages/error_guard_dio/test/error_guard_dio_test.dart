import 'package:dio/dio.dart';
import 'package:error_guard/error_guard.dart';
import 'package:error_guard_dio/error_guard_dio.dart';
import 'package:test/test.dart';

class _StubAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioGuardException & DioExceptionGuardX', () {
    test('fromDio captures HTTP metadata, default message, cause, and toMap()',
        () {
      final options = RequestOptions(
        path: 'https://api.example.com/users/42',
        method: 'GET',
      );
      final dioEx = DioException.badResponse(
        statusCode: 404,
        requestOptions: options,
        response: Response<Map<String, Object?>>(
          requestOptions: options,
          statusCode: 404,
          data: {'detail': 'User not found'},
        ),
      );

      final guarded = dioEx.toGuardException(prefix: 'UsersApi');

      expect(guarded, isA<CustomCheckedException<DioException>>());
      expect(guarded.prefix, equals('UsersApi'));
      expect(guarded.type, equals(DioExceptionType.badResponse));
      expect(guarded.statusCode, equals(404));
      expect(guarded.method, equals('GET'));
      expect(
          guarded.uri.toString(), equals('https://api.example.com/users/42'));
      expect(guarded.responseData, equals({'detail': 'User not found'}));
      expect(guarded.cause, same(dioEx));
      expect(
        guarded.toString(),
        contains(
            '(GET https://api.example.com/users/42 [404], type: badResponse)'),
      );

      final map = guarded.toMap();
      expect(map['dioType'], equals('badResponse'));
      expect(map['statusCode'], equals(404));
      expect(map['method'], equals('GET'));
      expect(map['uri'], equals('https://api.example.com/users/42'));
      expect(map['responseData'], equals({'detail': 'User not found'}));
    });

    test('supports custom ErrorMessage override', () {
      final options = RequestOptions(path: 'https://api.example.com/login');
      final dioEx = DioException.connectionTimeout(
        timeout: const Duration(seconds: 5),
        requestOptions: options,
      );

      final guarded = dioEx.toGuardException(
        prefix: 'Auth',
        errorMessage: const ErrorMessage(
          'Login request timed out.',
          locale: '로그인 요청 시간이 초과되었습니다.',
        ),
      );

      expect(guarded.message.english, equals('Login request timed out.'));
      expect(guarded.message.normalizedLocale, equals('로그인 요청 시간이 초과되었습니다.'));
    });
  });

  group('DioFutureGuardX', () {
    test('guardDio converts DioException to DioGuardException', () async {
      final options = RequestOptions(path: 'https://api.example.com/fail');
      final Future<Response<String>> failing = Future<Response<String>>.error(
        DioException.connectionError(
          requestOptions: options,
          reason: 'No internet',
        ),
      );

      await expectLater(
        failing.guardDio(prefix: 'Network'),
        throwsA(
          isA<DioGuardException>()
              .having((e) => e.prefix, 'prefix', 'Network')
              .having((e) => e.type, 'type', DioExceptionType.connectionError),
        ),
      );
    });

    test(
        'guardDioData promotes non-null data and throws CheckedException on null body',
        () async {
      final options = RequestOptions(path: 'https://api.example.com/ok');
      final Future<Response<String>> okFuture = Future<Response<String>>.value(
        Response<String>(
            requestOptions: options, statusCode: 200, data: 'hello'),
      );

      final String data = await okFuture.guardDioData(prefix: 'Api');
      expect(data, equals('hello'));

      final Future<Response<String>> emptyFuture =
          Future<Response<String>>.value(
        Response<String>(requestOptions: options, statusCode: 204, data: null),
      );

      await expectLater(
        emptyFuture.guardDioData(prefix: 'Api'),
        throwsA(isA<CheckedException<String?>>()),
      );
    });
  });

  group('ErrorGuardDioInterceptor', () {
    test('intercepts DioException and invokes onGuardException callback',
        () async {
      final List<DioGuardException> captured = [];
      final dio = Dio()
        ..httpClientAdapter = _StubAdapter((options) async {
          throw DioException.badResponse(
            statusCode: 500,
            requestOptions: options,
            response: Response<String>(
              requestOptions: options,
              statusCode: 500,
              data: 'Internal error',
            ),
          );
        })
        ..interceptors.add(
          ErrorGuardDioInterceptor(
            prefix: 'Http',
            onGuardException: captured.add,
          ),
        );

      await expectLater(
        dio.get<String>('https://api.example.com/boom'),
        throwsA(isA<DioException>()),
      );

      expect(captured, hasLength(1));
      expect(captured.single.prefix, equals('Http'));
      expect(captured.single.statusCode, equals(500));
    });
  });
}
