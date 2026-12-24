import 'package:error_guard/error_guard.dart';

// Mock model for demonstration
class User {
  final String id;
  final String name;

  const User({required this.id, required this.name});
  @override
  String toString() => 'User(id: $id, name: $name)';
}

Future<void> main() async {
  print('=== Error Guard v1.1.0: Comprehensive Example ===\n');

  // ---------------------------------------------------------------------------
  // 1. CheckedException (Predictable Business Logic Failures)
  // ---------------------------------------------------------------------------
  print('[Case 1] CheckedException - Validation Logic');
  try {
    const int age = 16;
    age.throwCheckedIf(
      (v) => v < 19,
      prefix: 'Auth',
      errorMessage: const ErrorMessage(
        'Access denied: User must be 19 or older.',
        locale: '접근 거부: 19세 이상만 이용 가능합니다.',
      ),
    );
  } catch (e) {
    print(e);
  }

  // ---------------------------------------------------------------------------
  // 2. UncheckedError (Unpredictable System/Programmer Errors)
  // ---------------------------------------------------------------------------
  print('\n[Case 2] UncheckedError - Critical Developer Error');
  try {
    const String? apiKey = null;
    apiKey.throwUncheckedIfNull(
      prefix: 'Config',
      errorMessage: const ErrorMessage(
        'API Key is missing. Check your environment variables.',
        locale: 'API 키가 누락되었습니다. 환경 변수를 확인하세요.',
      ),
    );
  } catch (e) {
    if (e is UncheckedError) {
      print(e);
      print('Stacktrace is captured: ${e.stackTrace != null}');
    }
  }

  // ---------------------------------------------------------------------------
  // 3. Type Promotion (Nullable to Non-Nullable, locale omitted)
  // ---------------------------------------------------------------------------
  print('\n[Case 3] Type Promotion');
  try {
    final String? nullableName = DateTime.now().year > 0 ? 'Gemini' : null;
    final String name = nullableName.throwCheckedIfNull(
      prefix: 'Data',
      errorMessage: const ErrorMessage('Name is missing'),
    );
    print('Promoted Value: $name (Type: ${name.runtimeType})');
  } catch (e) {
    print(e);
  }

  // ---------------------------------------------------------------------------
  // 4. Dart Core Templates with Dot Shorthands
  // ---------------------------------------------------------------------------
  print('\n[Case 4] Dart Core Templates (Dot Shorthands)');
  final formatEx = CheckedException.dartCore(
    value: 'invalid-date',
    info: DartExceptionMessage.format,
    offset: 7,
    locale: '날짜 형식이 올바르지 않습니다.',
  );
  print(formatEx);

  final rangeErr = UncheckedError.dartCore(
    value: 99,
    info: DartErrorMessage.outOfIndex,
    name: 'items',
    start: 0,
    end: 9,
    length: 10,
  );
  print(rangeErr);

  // ---------------------------------------------------------------------------
  // 5. Exception Chaining (cause) & Structured Logging (toMap)
  // ---------------------------------------------------------------------------
  print('\n[Case 5] Exception Chaining & toMap()');
  try {
    int.parse('abc');
  } catch (original) {
    final wrapped = 'abc'.toCheckedException(
      prefix: 'Parsing',
      errorMessage: const ErrorMessage('Failed to parse integer.'),
      cause: original,
    );
    print(wrapped);
    print('Structured Map: ${wrapped.toMap()}');
  }

  // ---------------------------------------------------------------------------
  // 6. Async Validation & Type Promotion (FutureNullableErrorGuardX)
  // ---------------------------------------------------------------------------
  print('\n[Case 6] Async Future Validation');
  final Future<String?> emailFuture = Future<String?>.value('user@example.com');
  final String validEmail = await emailFuture.throwCheckedIfOrNull(
    (v) => !v.contains('@'),
    prefix: 'Validator',
    errorMessage:
        const ErrorMessage('Invalid email format', locale: '잘못된 이메일 형식입니다.'),
  );
  print('Async Validated Email: $validEmail');
}
