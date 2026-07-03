import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _api = ApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.postForm('/auth/login', {
        'username': email,
        'password': password,
      });

      final token = response['access_token'];
      await _storage.write(key: AppConstants.keyJwtToken, value: token);
      
      await fetchProfile();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'Failed to connect to server';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _api.post('/auth/register', body: {
        'email': email,
        'password': password,
      });
      // Automatically login after successful registration
      await login(email, password);
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'Failed to connect to server';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await _api.get('/auth/me');
      _currentUser = User.fromJson(response);
    } catch (e) {
      _currentUser = null;
      await _storage.delete(key: AppConstants.keyJwtToken);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConstants.keyJwtToken);
    _currentUser = null;
    notifyListeners();
  }
}
