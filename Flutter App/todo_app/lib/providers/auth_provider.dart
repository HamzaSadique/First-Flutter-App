import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user; // Current user data
  bool _isLoading = false; // Loading state for UI
  String? _error; // Error message
  bool _obscurePassword = true; // Password visibility

  // Getters (read-only properties)
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;
  bool get obscurePassword => _obscurePassword;

  // Toggle password visibility (show/hide)
  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners(); // Update UI
  }

  // Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ========== LOGIN ==========
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners(); // Show loading spinner

    try {
      // Call login API
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      // Parse user data from response
      final userData = response['data']['user'];
      final token = response['data']['token'];

      _user = User.fromJson({
        ...userData,
        'token': token,
      });

      // Save token for auto-login
      await _apiService.saveToken(token);

      _isLoading = false;
      notifyListeners(); // Login success
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners(); // Show error
      return false;
    }
  }

  // ========== REGISTER ==========
  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.post('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      });

      _isLoading = false;
      notifyListeners();
      return true; // Registration success
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========== LOGOUT ==========
  Future<void> logout() async {
    _user = null;
    await _apiService.removeToken(); // Remove saved token
    notifyListeners();
  }

  // ========== AUTO LOGIN ==========
  Future<void> tryAutoLogin() async {
    final token = await _apiService.getToken();

    if (token != null && token.isNotEmpty) {
      try {
        // Verify token by getting profile
        final response = await _apiService.get('/auth/me');
        final userData = response['data']['user'];

        _user = User.fromJson({
          ...userData,
          'token': token,
        });

        notifyListeners();
      } catch (e) {
        // Token expired or invalid
        await _apiService.removeToken();
      }
    }
  }
}