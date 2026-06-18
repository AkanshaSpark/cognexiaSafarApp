import 'dart:math';

import 'auth_models.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  final Map<String, _AccountRecord> _accountsByEmail =
      <String, _AccountRecord>{};
  final Map<String, _AccountRecord> _accountsByMobile =
      <String, _AccountRecord>{};
  final Map<String, String> _otpByMobile = <String, String>{};

  LocalAuthRepository() {
    _seedDemoAccounts();
  }

  @override
  Future<AccountCheckResponse> checkAccount({required String input}) async {
    final normalizedInput = input.trim().toLowerCase();
    final isMobile =
        RegExp(r'^\d{10}$').hasMatch(input.replaceAll(RegExp(r'[^0-9]'), ''));
    if (isMobile) {
      final mobile = input.replaceAll(RegExp(r'[^0-9]'), '');
      final account = _accountsByMobile[mobile];
      if (account == null) {
        return const AccountCheckResponse.failure(
          'Account not found. Please register first.',
          failureType: AuthFailureType.userNotFound,
        );
      }
      return AccountCheckResponse.success(
        user: account.user,
        loginMethod: AuthLoginMethod.otp,
      );
    }

    final account = _accountsByEmail[normalizedInput];
    if (account == null) {
      return const AccountCheckResponse.failure(
        'Account not found. Please register first.',
        failureType: AuthFailureType.userNotFound,
      );
    }

    return AccountCheckResponse.success(
      user: account.user,
      loginMethod: AuthLoginMethod.password,
    );
  }

  @override
  Future<String?> requestOtp(String mobile) async {
    final normalized = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    if (!_accountsByMobile.containsKey(normalized)) {
      throw Exception('Account not found. Please register first.');
    }
    _otpByMobile[normalized] = '123456';
    return 'Development OTP: 123456';
  }

  @override
  Future<AuthResponse> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final normalized = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    final account = _accountsByMobile[normalized];
    if (account == null) {
      return const AuthResponse.failure(
        AuthFailureType.userNotFound,
        'Account not found. Please register first.',
      );
    }

    final expected = _otpByMobile[normalized] ?? '123456';
    if (otp != expected) {
      return const AuthResponse.failure(
        AuthFailureType.invalidOtp,
        'Invalid OTP',
      );
    }

    return AuthResponse.success(account.user, token: 'local-token-otp');
  }

  @override
  Future<AuthResponse> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final account = _accountsByEmail[normalized];
    if (account == null) {
      return const AuthResponse.failure(
        AuthFailureType.userNotFound,
        'Account not found. Please register first.',
      );
    }

    if (account.password != password) {
      return const AuthResponse.failure(
        AuthFailureType.invalidCredentials,
        'Invalid email or password',
      );
    }

    return AuthResponse.success(account.user, token: 'local-token-password');
  }

  @override
  Future<String> requestPasswordReset({required String email}) async {
    final normalized = email.trim().toLowerCase();
    if (!_accountsByEmail.containsKey(normalized)) {
      throw Exception('No account found for this email');
    }
    return 'Reset link sent to $normalized';
  }

  @override
  Future<AuthResponse> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final account = _accountsByEmail[normalized];
    if (account == null) {
      return const AuthResponse.failure(
        AuthFailureType.userNotFound,
        'Account not found',
      );
    }

    account.password = newPassword;
    return AuthResponse.success(account.user, token: 'local-token-reset');
  }

  @override
  Future<AuthResponse> register({
    required String username,
    required String mobile,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedMobile = mobile.replaceAll(RegExp(r'[^0-9]'), '');

    if (_accountsByEmail.containsKey(normalizedEmail) ||
        _accountsByMobile.containsKey(normalizedMobile)) {
      return const AuthResponse.failure(
        AuthFailureType.unknown,
        'User already exists with this email or mobile',
      );
    }

    final user = AuthUser(
      id: _newId(),
      name: username.trim(),
      email: normalizedEmail,
      mobile: normalizedMobile,
      isVerified: true,
      memberSince: DateTime.now(),
    );

    final record = _AccountRecord(user: user, password: password);
    _accountsByEmail[normalizedEmail] = record;
    _accountsByMobile[normalizedMobile] = record;

    return AuthResponse.success(user, token: 'local-token-register');
  }

  @override
  Future<AuthResponse> updateProfile({required AuthUser user}) async {
    final emailKey = user.email.trim().toLowerCase();
    final mobileKey = user.mobile.replaceAll(RegExp(r'[^0-9]'), '');

    final existing = _accountsByEmail[emailKey] ?? _accountsByMobile[mobileKey];
    if (existing == null) {
      return const AuthResponse.failure(
        AuthFailureType.userNotFound,
        'No active user found',
      );
    }

    final oldEmail = existing.user.email.toLowerCase();
    final oldMobile = existing.user.mobile.replaceAll(RegExp(r'[^0-9]'), '');

    existing.user = user;

    if (oldEmail != emailKey) {
      _accountsByEmail.remove(oldEmail);
    }
    if (oldMobile != mobileKey) {
      _accountsByMobile.remove(oldMobile);
    }

    _accountsByEmail[emailKey] = existing;
    _accountsByMobile[mobileKey] = existing;

    return AuthResponse.success(existing.user, token: 'local-token-profile');
  }

  void _seedDemoAccounts() {
    final demoUser = AuthUser(
      id: _newId(),
      name: 'Demo User',
      email: 'demo@gmail.com',
      mobile: '9876543210',
      city: 'Mumbai',
      isVerified: true,
      memberSince: DateTime.now().subtract(const Duration(days: 120)),
    );
    final demoRecord = _AccountRecord(user: demoUser, password: 'Demo@123');
    _accountsByEmail[demoUser.email] = demoRecord;
    _accountsByMobile[demoUser.mobile] = demoRecord;
  }

  String _newId() =>
      '${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(9999)}';
}

class _AccountRecord {
  _AccountRecord({required this.user, required this.password});

  AuthUser user;
  String password;
}
