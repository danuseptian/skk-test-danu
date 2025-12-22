/// User entity for user list display
class UserListItem {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isActive;
  final DateTime? createdAt;

  const UserListItem({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isActive = true,
    this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserListItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'UserListItem(id: $id, name: $name, email: $email, isActive: $isActive)';
}
