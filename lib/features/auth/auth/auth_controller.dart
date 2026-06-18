import 'package:flutter/material.dart';

import 'auth_models.dart';
import 'auth_repository.dart';
import '../services/session_service.dart';

class AuthController extends ChangeNotifier {
  AuthController({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;

  bool _isLoading = false;
  AuthUser? _currentUser;

  bool get isLoading => _isLoading;
  AuthUser? get currentUser => _currentUser;

  bool isMobileInput(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length == 10;
  }

  bool isEmailInput(String value) {
    final normalized = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized);
  }

  String normalizeMobile(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  Future<AccountCheckResponse> checkAccount({
    required String input,
  }) {
    return _withLoader(() => _repository.checkAccount(input: input));
  }

  Future<String?> requestOtp(String mobile) async {
    return _withLoader(() => _repository.requestOtp(mobile));
  }

  Future<AuthResponse> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final response = await _withLoader(
      () => _repository.verifyOtp(mobile: mobile, otp: otp),
    );
    if (response.isSuccess) {
      _applyAuthSuccess(response);
    }
    return response;
  }

  Future<AuthResponse> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final response = await _withLoader(
      () => _repository.loginWithPassword(email: email, password: password),
    );
    if (response.isSuccess) {
      _applyAuthSuccess(response);
    }
    return response;
  }

  Future<String> requestPasswordReset({
    required String email,
  }) async {
    return _withLoader(
      () => _repository.requestPasswordReset(email: email),
    );
  }

  Future<AuthResponse> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    return _withLoader(
      () => _repository.resetPassword(
        email: email,
        token: token,
        newPassword: newPassword,
      ),
    );
  }

  Future<AuthResponse> register({
    required String username,
    required String mobile,
    required String email,
    required String password,
  }) async {
    final response = await _withLoader(
      () => _repository.register(
        username: username,
        mobile: mobile,
        email: email,
        password: password,
      ),
    );
    if (response.isSuccess) {
      _applyAuthSuccess(response);
    }
    return response;
  }

  Future<AuthResponse> updateProfile({
    required String name,
    required String email,
    required String mobile,
    String city = '',
    String gender = '',
  }) async {
    final existing = _currentUser;
    if (existing == null) {
      return const AuthResponse.failure(
        AuthFailureType.userNotFound,
        'No active user found',
      );
    }

    final response = await _withLoader(
      () => _repository.updateProfile(
        user: existing.copyWith(
          name: name.trim(),
          email: email.trim().toLowerCase(),
          mobile: normalizeMobile(mobile),
          city: city.trim(),
          gender: gender.trim(),
        ),
      ),
    );
    if (response.isSuccess) {
      _currentUser = response.user;
      notifyListeners();
    }
    return response;
  }

  void _applyAuthSuccess(AuthResponse response) {
    final user = response.user;
    if (user == null) {
      return;
    }

    _currentUser = user;
    SessionService.instance.setSession(
      token: response.token,
      email: user.email,
      userName: user.name,
    );
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    SessionService.instance.clearSession();
    notifyListeners();
  }

  Future<T> _withLoader<T>(Future<T> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
