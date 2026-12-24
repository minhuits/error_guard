import 'package:error_guard/error_guard.dart';
import 'package:error_guard_fpdart/error_guard_fpdart.dart';

class UserProfile {
  final String name;

  const UserProfile(this.name);
}

GuardEither<String?, UserProfile> getUser(String? id) => id
    .toEitherIfNull(
      prefix: 'Storage',
      errorMessage: const ErrorMessage(
        'ID is required to fetch user.',
        locale: '사용자 조회를 위해 ID가 필요합니다.',
      ),
    )
    .map((_) => UserProfile('GuardAdmin'));

GuardTaskEither<String?, String> updateNickname(String? newName) => newName
    .toTaskEitherIfOrNull(
      (v) => v.isEmpty,
      prefix: 'Validation',
      errorMessage: const ErrorMessage('Name cannot be empty.'),
    )
    .map((name) => 'Successfully updated to $name');

Future<void> main() async {
  print('=== error_guard_fpdart Example ===\n');

  final userResult = getUser(null);
  userResult.match(
    (ex) => print('getUser failed:\n$ex\n'),
    (user) => print('User found: ${user.name}\n'),
  );

  final nicknameResult = await updateNickname('').run();
  nicknameResult.match(
    (ex) => print('updateNickname failed:\n$ex\n'),
    (msg) => print('Success: $msg\n'),
  );

  // CheckedException / Exception -> Left; Error / UncheckedError -> propagates
  final parsed = await FpErrorGuard.runAsync(
    () async => int.parse('not-a-number'),
    prefix: 'Parsing',
    errorMessage: const ErrorMessage('Failed to parse number.'),
  ).run();

  parsed.match(
    (ex) => print('FpErrorGuard caught:\n$ex'),
    (value) => print('Parsed: $value'),
  );
}
