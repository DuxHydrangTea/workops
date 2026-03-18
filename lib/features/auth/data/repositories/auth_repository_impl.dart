import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, User>> loginWithMicrosoft() async {
    try {
      final tokenModel = await remoteDatasource.loginWithMicrosoft();

      // Lưu tokens vào local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, tokenModel.accessToken);
      if (tokenModel.refreshToken != null) {
        await prefs.setString(
          AppConstants.refreshTokenKey,
          tokenModel.refreshToken!,
        );
      }

      // Decode user info từ id_token + lưu azure tokens
      final user = UserModel.fromIdToken(
        idToken: tokenModel.idToken ?? '',
        accessToken: tokenModel.accessToken,
        refreshToken: tokenModel.refreshToken,
      );

      // Kiểm tra email domain - chỉ cho phép tài khoản thuộc công ty
      if (!_isAllowedEmailDomain(user.email)) {
        // Xóa tokens đã lưu vì user không được phép
        await prefs.remove(AppConstants.tokenKey);
        await prefs.remove(AppConstants.refreshTokenKey);
        return const Left(
          ServerFailure('Tài khoản của bạn không thuộc tổ chức được phép đăng nhập.'),
        );
      }

      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  bool _isAllowedEmailDomain(String email) {
    final emailLower = email.toLowerCase();
    return ApiConstants.allowedEmailDomains.any(
      (domain) => emailLower.endsWith('@${domain.toLowerCase()}'),
    );
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.refreshTokenKey);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Logout failed: $e'));
    }
  }
}
