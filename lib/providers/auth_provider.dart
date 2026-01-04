import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService, this._storageService) {
    _checkLoginStatus();
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> _checkLoginStatus() async {
    if (_storageService.isLoggedIn()) {
      final userId = _storageService.getUserId();
      if (userId != null) {
        try {
          _user = await _apiService.getUser(userId);
          notifyListeners();
        } catch (e) {
          // If failed, clear storage
          await _storageService.clearAll();
        }
      }
    }
  }

  Future<bool> login(String userId) async {
    if (userId.trim().isEmpty) {
      _error = 'Please enter a User ID';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _apiService.login(userId.trim());

      // Save to local storage
      await _storageService.saveUserId(_user!.userId);
      await _storageService.saveUsername(_user!.username);
      await _storageService.setLoggedIn(true);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    }

    // Clear local storage
    await _storageService.clearAll();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
