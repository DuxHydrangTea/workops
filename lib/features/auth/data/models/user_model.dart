import 'dart:convert';

import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.status,
    super.authProvider,
    super.azureId,
    super.azureAccessToken,
    super.azureRefreshToken,
    super.createdAt,
    super.updatedAt,
  });

  /// Parse từ API response (khớp DB schema)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      status: (json['status'] as String?) ?? 'active',
      authProvider: (json['auth_provider'] as String?) ?? 'azure',
      azureId: json['azure_id'] as String?,
      azureAccessToken: json['azure_access_token'] as String?,
      azureRefreshToken: json['azure_refresh_token'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Tạo UserModel từ Microsoft id_token + tokens (dùng khi login)
  factory UserModel.fromIdToken({
    required String idToken,
    required String accessToken,
    String? refreshToken,
  }) {
    final parts = idToken.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid id_token');
    }

    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    final claims = json.decode(decoded) as Map<String, dynamic>;

    return UserModel(
      id: (claims['oid'] ?? claims['sub'] ?? '') as String,
      name: (claims['name'] ?? '') as String,
      email: (claims['email'] ?? claims['preferred_username'] ?? '') as String,
      authProvider: 'azure',
      azureId: (claims['oid'] ?? claims['sub'] ?? '') as String,
      azureAccessToken: accessToken,
      azureRefreshToken: refreshToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'status': status,
      'auth_provider': authProvider,
      'azure_id': azureId,
      'azure_access_token': azureAccessToken,
      'azure_refresh_token': azureRefreshToken,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
