// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_list_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userListControllerHash() =>
    r'2785a8279a36bd4173e8661a90571cf71841721f';

/// User list controller for managing user list state
///
/// Copied from [UserListController].
@ProviderFor(UserListController)
final userListControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      UserListController,
      List<UserListItem>
    >.internal(
      UserListController.new,
      name: r'userListControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$userListControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$UserListController = AutoDisposeAsyncNotifier<List<UserListItem>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
