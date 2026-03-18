import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String status;
  final String authProvider;
  final String? azureId;
  final String? azureAccessToken;
  final String? azureRefreshToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.status = 'active',
    this.authProvider = 'azure',
    this.azureId,
    this.azureAccessToken,
    this.azureRefreshToken,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        status,
        authProvider,
        azureId,
        azureAccessToken,
        azureRefreshToken,
        createdAt,
        updatedAt,
      ];
}