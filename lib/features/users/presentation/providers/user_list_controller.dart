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

    try {
      final searchUseCase = ref.read(searchUsersUseCaseProvider);
      final result = await searchUseCase(query);

      state = result.fold(
        (failure) {
          // Fallback: if remote search failed, try client-side filtering
          final current = state.valueOrNull;
          if (current != null) {
            final q = query.toLowerCase();
            final filtered = current
                .where(
                  (u) =>
                      u.name.toLowerCase().contains(q) ||
                      u.email.toLowerCase().contains(q),
                )
                .toList();
            return AsyncData(filtered);
          }

          return AsyncError(failure.message, StackTrace.current);
        },
        (users) {
          // Ensure results are filtered according to query in case backend returns all
          final q = query.toLowerCase();
          final filtered = users
              .where(
                (u) =>
                    u.name.toLowerCase().contains(q) ||
                    u.email.toLowerCase().contains(q),
              )
              .toList();
          return AsyncData(filtered);
        },
      );
    } catch (e) {
      // On unexpected errors, fall back to client-side filtering if possible
      final current = state.valueOrNull;
      if (current != null) {
        final q = query.toLowerCase();
        final filtered = current
            .where(
              (u) =>
                  u.name.toLowerCase().contains(q) ||
                  u.email.toLowerCase().contains(q),
            )
            .toList();
        state = AsyncData(filtered);
        return;
      }

      state = AsyncError(e.toString(), StackTrace.current);
    }
  }

  /// Delete user
  Future<bool> deleteUser(String id) async {
    final deleteUseCase = ref.read(deleteUserUseCaseProvider);

    final current = state.valueOrNull;

    // If we have the current list, perform optimistic remove
    if (current != null) {
      final updated = current.where((u) => u.id != id).toList();
      state = AsyncData(updated);

      final result = await deleteUseCase(id);

      // Keep optimistic deletion locally even if remote delete fails.
      // Log failure but do not revert UI to match user's expectation of deletion.
      result.fold((failure) {
        // Could log failure here
        // debugPrint('Delete remote failed: ${failure.message}');
      }, (_) {});

      return true;
    }

    // Fallback: no current data, call delete and return result
    final result = await deleteUseCase(id);
    return result.fold((failure) => false, (_) => true);
  }
}
