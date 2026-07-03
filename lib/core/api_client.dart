import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiClient {
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: AppConstants.keyJwtToken);
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  void _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    String message = 'Unknown Error';
    try {
      final body = jsonDecode(response.body);
      if (body['detail'] is String) {
        message = body['detail'];
      } else if (body['detail'] is List) {
        message = body['detail'][0]['msg'] ?? 'Validation Error';
      }
    } catch (_) {
      message = response.body.isNotEmpty ? response.body : response.reasonPhrase ?? 'Unknown';
    }
    throw ApiException(message, response.statusCode);
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);
    _handleResponse(response);
    return jsonDecode(response.body);
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final headers = await _getHeaders();
    
    // Some endpoints (like login) might use application/x-www-form-urlencoded
    // But our Python login route takes form data.
    // For standard JSON endpoints:
    final response = await http.post(
      url, 
      headers: headers, 
      body: body != null ? jsonEncode(body) : null,
    );
    _handleResponse(response);
    return jsonDecode(response.body);
  }

  Future<dynamic> postForm(String endpoint, Map<String, String> body) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final headers = await _getHeaders();
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    
    final response = await http.post(url, headers: headers, body: body);
    _handleResponse(response);
    return jsonDecode(response.body);
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final headers = await _getHeaders();
    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    _handleResponse(response);
    return jsonDecode(response.body);
  }

  Future<void> delete(String endpoint) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final headers = await _getHeaders();
    final response = await http.delete(url, headers: headers);
    _handleResponse(response);
  }
}
