import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_list_item.dart';
import '../repositories/user_list_repository.dart';

/// Use case for getting all users
class GetUsersUseCase {
  final UserListRepository _repository;

  const GetUsersUseCase(this._repository);

  Future<Either<Failure, List<UserListItem>>> call() {
    return _repository.getUsers();
  }
}

/// Use case for getting user by ID
class GetUserByIdUseCase {
  final UserListRepository _repository;

  const GetUserByIdUseCase(this._repository);

  Future<Either<Failure, UserListItem>> call(String id) {
    return _repository.getUserById(id);
  }
}

/// Use case for searching users
class SearchUsersUseCase {
  final UserListRepository _repository;

  const SearchUsersUseCase(this._repository);

  Future<Either<Failure, List<UserListItem>>> call(String query) {
    return _repository.searchUsers(query);
  }
}

/// Use case for deleting user
class DeleteUserUseCase {
  final UserListRepository _repository;

  const DeleteUserUseCase(this._repository);

  Future<Either<Failure, void>> call(String id) {
    return _repository.deleteUser(id);
  }
}
