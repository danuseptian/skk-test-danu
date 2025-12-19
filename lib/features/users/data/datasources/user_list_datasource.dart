import '../models/user_list_model.dart';

/// Abstract class for user list remote data source
abstract class UserListRemoteDataSource {
  /// Get all users
  Future<List<UserListModel>> getUsers();

  /// Get user by ID
  Future<UserListModel> getUserById(String id);

  /// Search users
  Future<List<UserListModel>> searchUsers(String query);

  /// Delete user
  Future<void> deleteUser(String id);
}
