/// User entity representing authenticated user
class User {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final bool isActive;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.isActive = true,
    this.createdAt,
  });

  /// Creates a copy of this User with optional new values
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ email.hashCode ^ name.hashCode;

  @override
  String toString() =>
      'User(id: $id, email: $email, name: $name, isActive: $isActive)';
}
