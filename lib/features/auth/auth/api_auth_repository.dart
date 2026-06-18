import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/app_api_config.dart';
import '../services/session_service.dart';
import 'auth_models.dart';
import 'auth_repository.dart';
import 'local_auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final LocalAuthRepository _fallback = LocalAuthRepository();

  Uri _uri(String path) {
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('${AppApiConfig.backendBaseUrl}/$normalized');
  }

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> get _authHeaders {
    final token = SessionService.instance.authToken;
    return {
      ..._headers,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<AccountCheckResponse> checkAccount({required String input}) async {
    return _withFallback(
      apiAction: () async {
        final response = await _post('auth/check-account', {'input': input});

        if (!response.isSuccess) {
          return AccountCheckResponse.failure(
            response.message ?? 'Account not found. Please register first.',
            failureType: response.failureType,
          );
        }

        final data = response.data;
        return AccountCheckResponse.success(
          user: _parseUser(data['user'] as Map<String, dynamic>),
          loginMethod: data['loginMethod'] == 'otp'
              ? AuthLoginMethod.otp
              : AuthLoginMethod.password,
        );
      },
      fallbackAction: () => _fallback.checkAccount(input: input),
    );
  }

  @override
  Future<String?> requestOtp(String mobile) async {
    return _withFallback(
      apiAction: () async {
        final response = await _post('auth/send-otp', {'input': mobile});
        if (!response.isSuccess) {
          throw Exception(response.message ?? 'Unable to send OTP');
        }

        final devOtp = response.data['devOtp'];
        if (devOtp is String && devOtp.isNotEmpty) {
          return 'Development OTP: $devOtp';
        }

        return response.data['message'] as String? ?? 'OTP sent';
      },
      fallbackAction: () => _fallback.requestOtp(mobile),
    );
  }

  @override
  Future<AuthResponse> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    return _withFallback(
      apiAction: () async {
        final response = await _post('auth/verify-otp', {
          'input': mobile,
          'otp': otp,
        });

        return _authResponse(response);
      },
      fallbackAction: () => _fallback.verifyOtp(mobile: mobile, otp: otp),
    );
  }

  @override
  Future<AuthResponse> loginWithPassword({
    required String email,
    required String password,
  }) async {
    return _withFallback(
      apiAction: () async {
        final response = await _post('auth/login', {
          'email': email,
          'password': password,
        });

        return _authResponse(response);
      },
      fallbackAction: () => _fallback.loginWithPassword(
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<String> requestPasswordReset({required String email}) async {
    return _fallback.requestPasswordReset(email: email);
  }

  @override
  Future<AuthResponse> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    return _fallback.resetPassword(
      email: email,
      token: token,
      newPassword: newPassword,
    );
  }

  @override
  Future<AuthResponse> register({
    required String username,
    required String mobile,
    required String email,
    required String password,
  }) async {
    return _withFallback(
      apiAction: () async {
        final response = await _post('auth/register', {
          'name': username,
          'mobile': mobile,
          'email': email,
          'password': password,
        });

        return _authResponse(response);
      },
      fallbackAction: () => _fallback.register(
        username: username,
        mobile: mobile,
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<AuthResponse> updateProfile({required AuthUser user}) async {
    return _withFallback(
      apiAction: () async {
        final response = await _patch('auth/me', {
          'name': user.name,
          'mobile': user.mobile,
          'email': user.email,
        });

        return _authResponse(response);
      },
      fallbackAction: () => _fallback.updateProfile(user: user),
    );
  }

  Future<_ApiResponse> _post(String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<_ApiResponse> _patch(String path, Map<String, dynamic> body) async {
    final response = await _client.patch(
      _uri(path),
      headers: _authHeaders,
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  _ApiResponse _decode(http.Response response) {
    final decoded = response.body.trim().isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    final success = decoded['success'] == true && response.statusCode < 400;
    final data = decoded['data'];
    return _ApiResponse(
      isSuccess: success,
      statusCode: response.statusCode,
      data: data is Map<String, dynamic> ? data : <String, dynamic>{},
      message: decoded['message'] as String?,
    );
  }

  AuthResponse _authResponse(_ApiResponse response) {
    if (!response.isSuccess) {
      return AuthResponse.failure(
        response.failureType,
        response.message ?? 'Authentication failed',
      );
    }

    final user = _parseUser(response.data['user'] as Map<String, dynamic>);
    final token = response.data['token'] as String?;

    SessionService.instance.setSession(
      token: token,
      email: user.email,
      userName: user.name,
    );

    return AuthResponse.success(user, token: token);
  }

  AuthUser _parseUser(Map<String, dynamic> json) {
    final createdAt = json['createdAt'] as String?;

    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      isVerified: true,
      memberSince: createdAt == null ? null : DateTime.tryParse(createdAt),
    );
  }

  Future<T> _withFallback<T>({
    required Future<T> Function() apiAction,
    required Future<T> Function() fallbackAction,
  }) async {
    try {
      return await apiAction();
    } on http.ClientException {
      return fallbackAction();
    } on FormatException {
      return fallbackAction();
    } on TimeoutException {
      return fallbackAction();
    }
  }
}

class _ApiResponse {
  const _ApiResponse({
    required this.isSuccess,
    required this.statusCode,
    required this.data,
    this.message,
  });

  final bool isSuccess;
  final int statusCode;
  final Map<String, dynamic> data;
  final String? message;

  AuthFailureType get failureType {
    if (statusCode == 401) {
      final lower = (message ?? '').toLowerCase();
      return lower.contains('otp')
          ? AuthFailureType.invalidOtp
          : AuthFailureType.invalidCredentials;
    }
    if (statusCode == 404) return AuthFailureType.userNotFound;
    return AuthFailureType.unknown;
  }
}
