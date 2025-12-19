import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user_list_item.dart';

part 'user_list_model.freezed.dart';
part 'user_list_model.g.dart';

/// User list item model with JSON serialization
@freezed
class UserListModel with _$UserListModel {
  const UserListModel._();

  const factory UserListModel({
    required String id,
    required String name,
    required String email,
    String? avatarUrl,
    DateTime? createdAt,
  }) = _UserListModel;

  factory UserListModel.fromJson(Map<String, dynamic> json) =>
      _$UserListModelFromJson(json);

  /// Convert to domain entity
  UserListItem toEntity() {
    return UserListItem(
      id: id,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      createdAt: createdAt,
    );
  }

  /// Create from domain entity
  factory UserListModel.fromEntity(UserListItem entity) {
    return UserListModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      avatarUrl: entity.avatarUrl,
      createdAt: entity.createdAt,
    );
  }
}
