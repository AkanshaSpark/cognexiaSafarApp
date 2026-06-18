enum AuthFailureType { invalidCredentials, userNotFound, network, unknown }

class AuthResponse {
  final bool isSuccess;
  final String? message;
  final AuthFailureType? failureType;

  const AuthResponse._({
    required this.isSuccess,
    this.message,
    this.failureType,
  });

  const AuthResponse.success({String? message})
    : this._(isSuccess: true, message: message);

  const AuthResponse.failure({
    required AuthFailureType failureType,
    String? message,
  }) : this._(isSuccess: false, failureType: failureType, message: message);
}
