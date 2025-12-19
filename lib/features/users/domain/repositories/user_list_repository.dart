import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_list_item.dart';

/// Abstract repository for user list operations
abstract class UserListRepository {
  /// Get list of all users
  Future<Either<Failure, List<UserListItem>>> getUsers();

  /// Get user by ID
  Future<Either<Failure, UserListItem>> getUserById(String id);

  /// Search users by name or email
  Future<Either<Failure, List<UserListItem>>> searchUsers(String query);

  /// Delete user by ID
  Future<Either<Failure, void>> deleteUser(String id);
}
