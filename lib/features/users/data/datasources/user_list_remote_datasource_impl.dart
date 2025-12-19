import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_list_model.dart';
import 'user_list_datasource.dart';

/// Implementation of UserListRemoteDataSource using ApiClient
class UserListRemoteDataSourceImpl implements UserListRemoteDataSource {
  final ApiClient _apiClient;

  UserListRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<UserListModel>> getUsers() async {
    try {
      final response = await _apiClient.get<List<dynamic>>('/users');

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      return response.data!
          .map((json) => UserListModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserListModel> getUserById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/users/$id');

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      return UserListModel.fromJson(response.data!);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<UserListModel>> searchUsers(String query) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/users',
        queryParameters: {'search': query},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      return response.data!
          .map((json) => UserListModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    try {
      await _apiClient.delete('/users/$id');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }
}

/// Mock implementation for development/testing
class UserListMockDataSource implements UserListRemoteDataSource {
  final List<UserListModel> _mockUsers = [
    UserListModel(
      id: '1',
      name: 'John Doe',
      email: 'john.doe@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    UserListModel(
      id: '2',
      name: 'Jane Smith',
      email: 'jane.smith@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    UserListModel(
      id: '3',
      name: 'Bob Johnson',
      email: 'bob.johnson@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    UserListModel(
      id: '4',
      name: 'Alice Brown',
      email: 'alice.brown@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    UserListModel(
      id: '5',
      name: 'Charlie Wilson',
      email: 'charlie.wilson@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    UserListModel(
      id: '6',
      name: 'Diana Miller',
      email: 'diana.miller@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    UserListModel(
      id: '7',
      name: 'Edward Davis',
      email: 'edward.davis@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    UserListModel(
      id: '8',
      name: 'Fiona Garcia',
      email: 'fiona.garcia@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  Future<List<UserListModel>> getUsers() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockUsers;
  }

  @override
  Future<UserListModel> getUserById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final user = _mockUsers.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException('User not found'),
    );
    return user;
  }

  @override
  Future<List<UserListModel>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final lowercaseQuery = query.toLowerCase();
    return _mockUsers
        .where(
          (u) =>
              u.name.toLowerCase().contains(lowercaseQuery) ||
              u.email.toLowerCase().contains(lowercaseQuery),
        )
        .toList();
  }

  @override
  Future<void> deleteUser(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockUsers.removeWhere((u) => u.id == id);
  }
}
