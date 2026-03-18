import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // TODO: Implement refresh token logic here
      // final newToken = await _refreshToken();
      // if (newToken != null) {
      //   err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
      //   final response = await Dio().fetch(err.requestOptions);
      //   return handler.resolve(response);
      // }
    }

    handler.next(err);
  }
}