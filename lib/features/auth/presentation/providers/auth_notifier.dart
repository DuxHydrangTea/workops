import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/di/injection_container.dart' as di;
import 'auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository authRepository;

  AuthNotifier({required this.authRepository}) : super(AuthInitial());

  Future<void> loginWithMicrosoft() async {
    state = AuthLoading();
    final result = await authRepository.loginWithMicrosoft();
    result.fold(
      (failure) => state = AuthFailure(message: failure.message),
      (user) => state = AuthAuthenticated(user: user),
    );
  }

  Future<void> logout() async {
    state = AuthLoading();
    final result = await authRepository.logout();
    result.fold(
      (failure) => state = AuthFailure(message: failure.message),
      (_) => state = AuthInitial(),
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(authRepository: di.sl()),
);
