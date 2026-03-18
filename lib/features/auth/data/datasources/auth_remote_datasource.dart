import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/auth_token_model.dart';

abstract class AuthRemoteDatasource {
  Future<AuthTokenModel> loginWithMicrosoft();
  Future<void> logout();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  AuthRemoteDatasourceImpl();

  @override
  Future<AuthTokenModel> loginWithMicrosoft() async {
    try {
      final codeVerifier = _generateCodeVerifier();
      final codeChallenge = _generateCodeChallenge(codeVerifier);

      final authorizeUrl = Uri.parse(ApiConstants.authorizeUrl)
          .replace(
            queryParameters: {
              'client_id': ApiConstants.clientId,
              'response_type': 'code',
              'redirect_uri': ApiConstants.callbackUrl,
              'scope': ApiConstants.scopes,
              'code_challenge': codeChallenge,
              'code_challenge_method': 'S256',
            },
          )
          .toString();

      final result = await FlutterWebAuth2.authenticate(
        url: authorizeUrl,
        callbackUrlScheme: ApiConstants.callbackScheme,
      );

      final code = Uri.parse(result).queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw const ServerException(message: 'No authorization code received');
      }

      final tokenResponse = await Dio().post(
        ApiConstants.tokenUrl,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        data: {
          'client_id': ApiConstants.clientId,
          'code': code,
          'redirect_uri': ApiConstants.callbackUrl,
          'grant_type': 'authorization_code',
          'code_verifier': codeVerifier,
        },
      );

      return AuthTokenModel.fromJson(tokenResponse.data);
    } on DioException catch (e) {
      throw ServerException(
        message:
            e.response?.data?['error_description'] ?? 'Token exchange failed',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: 'Microsoft login failed: $e');
    }
  }

  @override
  Future<void> logout() async {}

  String _generateCodeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(64, (_) => random.nextInt(256));
    return base64UrlEncode(values).replaceAll('=', '');
  }

  String _generateCodeChallenge(String codeVerifier) {
    final bytes = utf8.encode(codeVerifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }
}
