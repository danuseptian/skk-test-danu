import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/user_list_item.dart';
import 'user_list_providers.dart';

part 'user_list_controller.g.dart';

/// User list controller for managing user list state
@riverpod
class UserListController extends _$UserListController {
  @override
  Future<List<UserListItem>> build() async {
    return _fetchUsers();
  }

  Future<List<UserListItem>> _fetchUsers() async {
    final getUsersUseCase = ref.read(getUsersUseCaseProvider);
    final result = await getUsersUseCase();

    return result.fold(
      (failure) => throw Exception(failure.message),
      (users) => users,
    );
  }

  /// Refresh user list
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchUsers());
  }

  /// Search users
  Future<void> search(String query) async {
    if (query.isEmpty) {
      state = const AsyncLoading();
      state = await AsyncValue.guard(() => _fetchUsers());
      return;
    }

    state = const AsyncLoading();
    final searchUseCase = ref.read(searchUsersUseCaseProvider);
    final result = await searchUseCase(query);

    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (users) => AsyncData(users),
    );
  }

  /// Delete user
  Future<bool> deleteUser(String id) async {
    final deleteUseCase = ref.read(deleteUserUseCaseProvider);
    final result = await deleteUseCase(id);

    return result.fold((failure) => false, (_) {
      // Remove user from current list
      state.whenData((users) {
        state = AsyncData(users.where((u) => u.id != id).toList());
      });
      return true;
    });
  }
}
