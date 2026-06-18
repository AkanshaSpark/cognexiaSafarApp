enum AuthFailureType { invalidOtp, invalidCredentials, userNotFound, unknown }
enum AuthLoginMethod { password, otp }

class AuthUser {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String city;
  final String gender;
  final bool isVerified;
  final DateTime? memberSince;
  final String? profileImage;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    this.city = '',
    this.gender = '',
    this.isVerified = false,
    this.memberSince,
    this.profileImage,
  });

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? city,
    String? gender,
    bool? isVerified,
    DateTime? memberSince,
    String? profileImage,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      city: city ?? this.city,
      gender: gender ?? this.gender,
      isVerified: isVerified ?? this.isVerified,
      memberSince: memberSince ?? this.memberSince,
      profileImage: profileImage ?? this.profileImage,
    );
  }

  int get profileCompletion {
    var filled = 0;
    if (name.trim().isNotEmpty) filled++;
    if (email.trim().isNotEmpty) filled++;
    if (mobile.trim().isNotEmpty) filled++;
    if (city.trim().isNotEmpty) filled++;
    if (gender.trim().isNotEmpty) filled++;
    if (profileImage?.trim().isNotEmpty == true) filled++;
    return ((filled / 6) * 100).round();
  }
}

class AuthResponse {
  final bool isSuccess;
  final AuthUser? user;
  final AuthFailureType? failureType;
  final String? token;
  final String? error;
  final String? infoMessage;

  const AuthResponse.success(this.user, {this.token, this.infoMessage})
      : isSuccess = true,
        failureType = null,
        error = null;

  const AuthResponse.successMessage(this.infoMessage)
      : isSuccess = true,
        user = null,
        token = null,
        failureType = null,
        error = null;

  const AuthResponse.failure(this.failureType, this.error)
      : isSuccess = false,
        user = null,
        token = null,
        infoMessage = null;

  String? get message => error ?? infoMessage;
}

class AccountCheckResponse {
  final bool isSuccess;
  final AuthUser? user;
  final AuthLoginMethod? loginMethod;
  final String? error;
  final AuthFailureType? failureType;

  const AccountCheckResponse.success({
    required this.user,
    required this.loginMethod,
  })  : isSuccess = true,
        error = null,
        failureType = null;

  const AccountCheckResponse.failure(this.error, {this.failureType})
      : isSuccess = false,
        user = null,
        loginMethod = null;

  String? get message => error;
  bool get shouldUsePassword => loginMethod == AuthLoginMethod.password;
  bool get shouldUseOtp => loginMethod == AuthLoginMethod.otp;
}
