import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User data model with JSON serialization
/// Supports both old API (PascalCase) and new API (camelCase) formats
class UserModel {
  final String id;
  final String email;
  final String name;
  final String? fullName;
  final bool isActive;
  final String? token;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.fullName,
    this.isActive = true,
    this.token,
    this.createdAt,
  });

  /// Create UserModel from new signup API response (camelCase)
  /// Response format: { id, email, fullName, isActive, createdAt }
  factory UserModel.fromSignupResponse(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['fullName'] as String? ?? '',
      fullName: json['fullName'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  /// Create UserModel from old API response (PascalCase)
  /// Response format: { Id, Name, Email, Token }
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Check if it's new API format (has 'id' as string) or old format (has 'Id' as int)
    if (json.containsKey('id') && json['id'] is String) {
      return UserModel.fromSignupResponse(json);
    }

    return UserModel(
      id: (json['Id'] as int? ?? 0).toString(),
      email: json['Email'] as String? ?? '',
      name: json['Name'] as String? ?? '',
      token: json['Token'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'fullName': fullName,
      'isActive': isActive,
      'token': token,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  /// Convert to User entity
  User toEntity() {
    return User(
      id: id,
      email: email,
      name: fullName ?? name,
      avatarUrl: null,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  /// Create UserModel from User entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      name: user.name,
      isActive: user.isActive,
      createdAt: user.createdAt,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? fullName,
    bool? isActive,
    String? token,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      fullName: fullName ?? this.fullName,
      isActive: isActive ?? this.isActive,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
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

/// Validation error from API
class ApiValidationError {
  final String field;
  final String message;

  const ApiValidationError({required this.field, required this.message});

  factory ApiValidationError.fromJson(Map<String, dynamic> json) {
    return ApiValidationError(
      field: json['field'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

/// Auth response model from API
/// Supports both old and new API formats
class AuthResponse {
  final UserModel user;
  final String accessToken;
  final String? refreshToken;
  final String? message;
  final bool success;

  const AuthResponse({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    this.message,
    this.success = true,
  });

  /// Parse new signup API response
  /// Format: { success, message, data: { user: {...}, token: "..." } }
  factory AuthResponse.fromSignupResponse(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final userData = data?['user'] as Map<String, dynamic>?;
    final token = data?['token'] as String? ?? '';

    return AuthResponse(
      user: userData != null
          ? UserModel.fromSignupResponse(userData)
          : const UserModel(id: '', email: '', name: ''),
      accessToken: token,
      message: json['message'] as String?,
      success: json['success'] as bool? ?? false,
    );
  }

  /// Parse old API response which returns user data directly
  /// Format: { Id, Name, Email, Token, Message, ... }
  factory AuthResponse.fromApiResponse(Map<String, dynamic> json) {
    // Check if it's the new API format (has 'success' and 'data' fields)
    if (json.containsKey('success') && json.containsKey('data')) {
      return AuthResponse.fromSignupResponse(json);
    }

    // Old API format: user data is at root level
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
      success: json['success'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'message': message,
      'success': success,
    };
  }
}
