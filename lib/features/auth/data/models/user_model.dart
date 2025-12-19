import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User data model with JSON serialization
/// Maps to API response from restapi.adequateshop.com
/// API returns PascalCase fields: Id, Name, Email, Token
class UserModel {
  final int id;
  final String email;
  final String name;
  final String? token;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.token,
  });

  /// Create UserModel from JSON (API returns PascalCase)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['Id'] as int? ?? 0,
      email: json['Email'] as String? ?? '',
      name: json['Name'] as String? ?? '',
      token: json['Token'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'Id': id, 'Email': email, 'Name': name, 'Token': token};
  }

  /// Convert to User entity
  User toEntity() {
    return User(
      id: id.toString(),
      email: email,
      name: name,
      avatarUrl: null,
      createdAt: null,
    );
  }

  /// Create UserModel from User entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: int.tryParse(user.id) ?? 0,
      email: user.email,
      name: user.name,
    );
  }

  UserModel copyWith({int? id, String? email, String? name, String? token}) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      token: token ?? this.token,
    );
  }
}

/// Login request model
@freezed
class LoginRequest with _$LoginRequest {
  const factory LoginRequest({
    required String email,
    required String password,
  }) = _LoginRequest;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
}

/// Register request model
@freezed
class RegisterRequest with _$RegisterRequest {
  const factory RegisterRequest({
    required String name,
    required String email,
    required String password,
  }) = _RegisterRequest;

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);
}

/// Auth response model from API
/// The API returns user data directly with token included
class AuthResponse {
  final UserModel user;
  final String accessToken;
  final String? refreshToken;
  final String? message;

  const AuthResponse({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    this.message,
  });

  /// Parse API response which returns user data directly
  factory AuthResponse.fromApiResponse(Map<String, dynamic> json) {
    // API returns: { Id, Name, Email, Token, Message, ... }
    final user = UserModel.fromJson(json);
    return AuthResponse(
      user: user,
      accessToken: json['Token'] as String? ?? '',
      message: json['Message'] as String?,
    );
  }

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String?,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'message': message,
    };
  }
}
