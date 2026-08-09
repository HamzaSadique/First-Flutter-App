import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiService {
  // Secure storage for saving JWT token safely
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Save token after login
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // Get saved token
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Remove token on logout
  Future<void> removeToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // Build headers with Authorization token
  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // POST request - for creating data (login, register, add todo)
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .post(url, headers: headers, body: json.encode(data))
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // GET request - for fetching data (profile, todos)
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .get(url, headers: headers)
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // PUT request - for updating data (edit todo)
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .put(url, headers: headers, body: json.encode(data))
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE request - for deleting data (delete todo)
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .delete(url, headers: headers)
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // PATCH request - for partial updates (toggle todo)
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .patch(
            url,
            headers: headers,
            body: data != null ? json.encode(data) : null,
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Handle API response
  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = json.decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body; // Success response
    } else {
      // Error response
      throw Exception(body['message'] ?? 'Something went wrong');
    }
  }

  // Handle errors
  Exception _handleError(dynamic error) {
    if (error.toString().contains('timeout')) {
      return Exception('Connection timeout. Please check your internet.');
    }
    if (error.toString().contains('SocketException')) {
      return Exception('No internet connection.');
    }
    return Exception(error.toString().replaceAll('Exception: ', ''));
  }
}