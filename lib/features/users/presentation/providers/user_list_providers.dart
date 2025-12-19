import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/network_info.dart';
import '../../data/datasources/user_list_datasource.dart';
import '../../data/datasources/user_list_remote_datasource_impl.dart';
import '../../data/repositories/user_list_repository_impl.dart';
import '../../domain/repositories/user_list_repository.dart';
import '../../domain/usecases/user_list_usecases.dart';

part 'user_list_providers.g.dart';

// ==================== Data Sources ====================

@riverpod
UserListRemoteDataSource userListRemoteDataSource(Ref ref) {
  // Use mock data source for development
  return UserListMockDataSource();

  // For production, use:
  // final apiClient = ref.watch(apiClientProvider);
  // return UserListRemoteDataSourceImpl(apiClient);
}

// ==================== Network Info ====================

@riverpod
NetworkInfo userListNetworkInfo(Ref ref) {
  return NetworkInfoImpl();
}

// ==================== Repository ====================

@riverpod
UserListRepository userListRepository(Ref ref) {
  return UserListRepositoryImpl(
    remoteDataSource: ref.watch(userListRemoteDataSourceProvider),
    networkInfo: ref.watch(userListNetworkInfoProvider),
  );
}

// ==================== Use Cases ====================

@riverpod
GetUsersUseCase getUsersUseCase(Ref ref) {
  return GetUsersUseCase(ref.watch(userListRepositoryProvider));
}

@riverpod
GetUserByIdUseCase getUserByIdUseCase(Ref ref) {
  return GetUserByIdUseCase(ref.watch(userListRepositoryProvider));
}

@riverpod
SearchUsersUseCase searchUsersUseCase(Ref ref) {
  return SearchUsersUseCase(ref.watch(userListRepositoryProvider));
}

@riverpod
DeleteUserUseCase deleteUserUseCase(Ref ref) {
  return DeleteUserUseCase(ref.watch(userListRepositoryProvider));
}
