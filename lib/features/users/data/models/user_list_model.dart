import '../../domain/entities/user_list_item.dart';

/// User list item model with JSON serialization
/// Supports new API format with fullName and isActive fields
class UserListModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isActive;
  final DateTime? createdAt;

  const UserListModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isActive = true,
    this.createdAt,
  });

  /// Create from new API response format
  /// API returns: { id, fullName, email, isActive, createdAt }
  factory UserListModel.fromJson(Map<String, dynamic> json) {
    return UserListModel(
      id: json['id'] as String? ?? '',
      name: json['fullName'] as String? ?? json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl:
          json['avatarUrl'] as String? ??
          json['imageUrl'] as String? ??
          json['image_url'] as String?,
      isActive: json['isActive'] as bool? ?? json['active'] as bool? ?? true,
      createdAt: () {
        final raw =
            json['createdAt'] ?? json['dateJoined'] ?? json['date_joined'];
        if (raw == null) return null;
        if (raw is String) return DateTime.tryParse(raw);
        if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
        return null;
      }(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'isActive': isActive,
      'dateJoined': createdAt?.toIso8601String(),
    };
  }

  /// Convert to domain entity
  UserListItem toEntity() {
    return UserListItem(
      id: id,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      isActive: isActive,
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
      isActive: entity.isActive,
      createdAt: entity.createdAt,
    );
  }

  UserListModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return UserListModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
