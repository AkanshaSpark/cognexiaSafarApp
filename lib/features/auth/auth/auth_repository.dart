import 'auth_models.dart';

abstract class AuthRepository {
  Future<AccountCheckResponse> checkAccount({
    required String input,
  });

  Future<String?> requestOtp(String mobile);

  Future<AuthResponse> verifyOtp({
    required String mobile,
    required String otp,
  });

  Future<AuthResponse> loginWithPassword({
    required String email,
    required String password,
  });

  Future<String> requestPasswordReset({
    required String email,
  });

  Future<AuthResponse> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  });

  Future<AuthResponse> register({
    required String username,
    required String mobile,
    required String email,
    required String password,
  });

  Future<AuthResponse> updateProfile({
    required AuthUser user,
  });
}
