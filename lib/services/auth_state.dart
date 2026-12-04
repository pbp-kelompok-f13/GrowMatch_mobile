import 'package:flutter/foundation.dart';

import 'api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;

  String? get token => _token;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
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
    } on ApiException {
      // Continue with local logout even if server logout fails.
    } finally {
      _token = null;
      notifyListeners();
    }
  }
}
