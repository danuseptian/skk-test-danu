import 'package:dio/dio.dart';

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
      final response = await _apiClient.get('/users');

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // If API returns a plain list of users
      if (data is List) {
        return data
            .map((e) => UserListModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      // If API returns nested response: { success, data: { users: [...] } }
      if (data is Map<String, dynamic>) {
        if (data['success'] == false) {
          throw ServerException(
            data['message']?.toString() ?? 'Failed to get users',
          );
        }

        final responseData = data['data'] as Map<String, dynamic>?;
        final usersJson = responseData?['users'] as List<dynamic>? ?? [];

        return usersJson
            .map((json) => UserListModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ServerException('Unexpected users response format');
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserListModel> getUserById(String id) async {
    try {
      final response = await _apiClient.get('/users/$id');

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // If API returns user object directly
      if (data is Map<String, dynamic> && data.containsKey('id')) {
        return UserListModel.fromJson(data);
      }

      // Nested response: { success, data: { user: {...} } }
      if (data is Map<String, dynamic>) {
        if (data['success'] == false) {
          throw ServerException(
            data['message']?.toString() ?? 'Failed to get user',
          );
        }

        final responseData = data['data'] as Map<String, dynamic>?;
        final userJson = responseData?['user'] as Map<String, dynamic>?;

        if (userJson == null) {
          throw const ServerException('User data not found');
        }

        return UserListModel.fromJson(userJson);
      }

      throw const ServerException('Unexpected user response format');
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<UserListModel>> searchUsers(String query) async {
    try {
      final response = await _apiClient.get(
        '/users',
        queryParameters: {'search': query},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      if (data is List) {
        return data
            .map((e) => UserListModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      if (data is Map<String, dynamic>) {
        if (data['success'] == false) {
          throw ServerException(
            data['message']?.toString() ?? 'Failed to search users',
          );
        }

        final responseData = data['data'] as Map<String, dynamic>?;
        final usersJson = responseData?['users'] as List<dynamic>? ?? [];

        return usersJson
            .map((json) => UserListModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ServerException('Unexpected users response format');
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    try {
      await _apiClient.delete('/users/$id');
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Handle Dio exceptions for users API errors
  Never _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;

    if (responseData is Map<String, dynamic>) {
      final message = responseData['message'] as String?;

      // Handle 401 - Invalid token
      if (statusCode == 401) {
        throw UnauthorizedException(
          message ?? 'Token tidak valid atau tidak ditemukan',
        );
      }

      // Handle 403 - Token expired
      if (statusCode == 403) {
        throw ForbiddenException(message ?? 'Token sudah kadaluarsa');
      }

      // Handle other errors with message
      if (message != null) {
        throw ServerException(message, statusCode);
      }
    }

    // Handle based on status code
    switch (statusCode) {
      case 401:
        throw const UnauthorizedException(
          'Token tidak valid atau tidak ditemukan',
        );
      case 403:
        throw const ForbiddenException('Token sudah kadaluarsa');
      case 404:
        throw const NotFoundException('User tidak ditemukan');
      case 500:
        throw const ServerException('Server error', 500);
      default:
        throw ServerException(
          e.message ?? 'Network error occurred',
          statusCode,
        );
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
