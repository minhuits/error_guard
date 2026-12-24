import 'package:error_guard/error_guard.dart';
import 'package:fpdart/fpdart.dart';

class UserProfile {
  final String name;

  const UserProfile(this.name);
}

// 1. Repository layer returning Either
Either<CheckedException<String?>, UserProfile> getUser(String? id) =>
    switch (id) {
      null => Left(
          id.toCheckedException(
            prefix: 'Storage',
            errorMessage: const ErrorMessage(
              'ID is required to fetch user',
              locale: '사용자 조회를 위해 ID가 필요합니다.',
            ),
          ),
        ),
      final String _ => Right(UserProfile('GuardAdmin')),
    };

// 2. Business logic using TaskEither
TaskEither<CheckedException<String?>, String> updateNickname(String? newName) {
  return TaskEither<CheckedException<String?>, String>.fromEither(
    newName == null || newName.isEmpty
        ? Left<CheckedException<String?>, String>(
            newName.toCheckedException(
              prefix: 'Validation',
              errorMessage: const ErrorMessage('Name cannot be empty'),
            ),
          )
        : Right<CheckedException<String?>, String>(newName),
  ).map((name) => 'Successfully updated to $name');
}

void main() async {
  print('=== Error Guard + Fpdart Integration ===\n');

  // Example 1: Handling Either
  final result = getUser(null);
  result.fold(
    (exception) => print('Error in functional flow:\n$exception'),
    (user) => print('User found: ${user.name}'),
  );

  print('\n---');

  // Example 2: Handling TaskEither
  final task = updateNickname('');
  final taskResult = await task.run();
  taskResult.match(
    (e) => print('Task Failed:\n$e'),
    (s) => print('Task Success: $s'),
  );
}
