class AuthTokenModel {
  final String accessToken;
  final String? refreshToken;
  final String? idToken;
  final int? expiresIn;

  const AuthTokenModel({
    required this.accessToken,
    this.refreshToken,
    this.idToken,
    this.expiresIn,
  });

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      idToken: json['id_token'] as String?,
      expiresIn: json['expires_in'] as int?,
    );
  }
}
