import 'package:flutter/foundation.dart';

import 'api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(
    this._apiClient, {
    String? initialToken,
    String? initialUsername,
    bool initialIsStaff = false,
  }) : _token = initialToken,
       _username = initialUsername,
       _isStaff = initialIsStaff;

  final ApiClient _apiClient;
  String? _token;
  String? _username;
  bool _isStaff;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;
  bool get isStaff => isLoggedIn && _isStaff;

  Future<void> login(String username, String password) async {
    final result = await _apiClient.obtainToken(username, password);
    _token = result.token;
    _username = result.username;
    _isStaff = result.isStaff;
    notifyListeners();
  }

  Future<void> register(
    String username,
    String password,
    String passwordConfirmation,
  ) {
    return _apiClient.register(username, password, passwordConfirmation);
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;

    try {
      await _apiClient.logout(token: current);
    } on Exception {
      // Continue with local logout even if server logout fails.
    } finally {
      _token = null;
      _username = null;
      _isStaff = false;
      notifyListeners();
    }
  }
}
