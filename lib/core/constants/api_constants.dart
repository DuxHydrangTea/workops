import 'package:workops/configs/api_secrets.dart';

class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:8080';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String tenantId = ApiSecrets.tenantId;
  static const String clientId = ApiSecrets.clientId;
  static const String scopes = 'openid profile email';

  static String get authorizeUrl => ApiSecrets.authorizeUrl;
  static String get tokenUrl => ApiSecrets.tokenUrl;

  static const List<String> allowedEmailDomains = ['co-pro.vn'];

  // Callback
  static const String callbackScheme = 'workops';
  static const String callbackUrl = 'workops://callback';

  // Backend endpoints
  static const String profile = '/profile';
  static const String logout = '/auth/logout';
}
