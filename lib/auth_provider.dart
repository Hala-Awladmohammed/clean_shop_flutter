import 'package:flutter/material.dart';
import 'auth_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _userInfo;
  String? _token;

  Map<String, dynamic>? get userInfo => _userInfo;
  String? get token => _token;

  final AuthService _authService = AuthService();

  Future<void> register(String username, String email, String password) async {
    try {
      final response = await _authService.register(
        username: username,
        email: email,
        password: password,
      );
      _userInfo = response;
      _token = response['access'];
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await _authService.login(email: email, password: password);
      _userInfo = response;
      _token = response['access'];
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _userInfo = null;
    _token = null;
    notifyListeners();
  }

  Future<bool> isAuthenticated() async {
    final token = await _authService.getAccessToken();
    return token != null;
  }
}