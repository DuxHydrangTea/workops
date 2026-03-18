import 'package:dio/dio.dart';
import '../errors/exceptions.dart';

T handleResponse<T>(Response response, T Function(dynamic) fromJson) {
  if (response.statusCode == 200 || response.statusCode == 201) {
    return fromJson(response.data);
  } else if (response.statusCode == 401) {
    throw UnauthorizedException(
      message: response.data['message'] ?? 'Unauthorized',
    );
  } else {
    throw ServerException(
      message: response.data['message'] ?? 'Server error',
      statusCode: response.statusCode,
    );
  }
}

ServerException handleDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const ServerException(message: 'Connection timeout');
    case DioExceptionType.connectionError:
      return const ServerException(message: 'No internet connection');
    case DioExceptionType.badResponse:
      return ServerException(
        message: e.response?.data?['message'] ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    default:
      return ServerException(message: e.message ?? 'Unknown error');
  }
}