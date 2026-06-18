import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();
  static const String _authTokenKey = 'session.authToken';
  static const String _sessionEmailKey = 'session.email';
  static const String _userNameKey = 'session.userName';

  String? _authToken;
  String? _sessionEmail;
  String? _userName;
  SharedPreferences? _prefs;

  String? get authToken => _authToken;
  String? get userName => _userName;

  bool get isAuthenticated => _authToken != null && _authToken!.isNotEmpty;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _authToken = _prefs!.getString(_authTokenKey);
    _sessionEmail = _prefs!.getString(_sessionEmailKey);
    _userName = _prefs!.getString(_userNameKey);
  }

  String get sessionEmail {
    return _sessionEmail ??=
        'guest_${DateTime.now().millisecondsSinceEpoch}@CognexiaSafar.local';
  }

  void setAuthToken(String? token) {
    _authToken = token;
    _persistSession();
  }

  void setSession({
    required String? token,
    String? email,
    String? userName,
  }) {
    _authToken = token;
    if (email != null && email.isNotEmpty) {
      _sessionEmail = email;
    }
    if (userName != null && userName.isNotEmpty) {
      _userName = userName;
    }
    _persistSession();
  }

  void clearSession() {
    _authToken = null;
    _sessionEmail = null;
    _userName = null;
    _persistSession();
  }

  Future<void> _persistSession() async {
    _prefs ??= await SharedPreferences.getInstance();

    if (_authToken == null || _authToken!.isEmpty) {
      await _prefs!.remove(_authTokenKey);
    } else {
      await _prefs!.setString(_authTokenKey, _authToken!);
    }

    if (_sessionEmail == null || _sessionEmail!.isEmpty) {
      await _prefs!.remove(_sessionEmailKey);
    } else {
      await _prefs!.setString(_sessionEmailKey, _sessionEmail!);
    }

    if (_userName == null || _userName!.isEmpty) {
      await _prefs!.remove(_userNameKey);
    } else {
      await _prefs!.setString(_userNameKey, _userName!);
    }
  }
}
