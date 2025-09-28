import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  needsVerification,
}

class AuthProvider with ChangeNotifier {
  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get needsVerification => _state == AuthState.needsVerification;

  // Private methods
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  // Public methods
  void clearError() {
    _setError(null);
  }

  Future<void> checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      
      if (userJson != null) {
        // Parse stored user data
        final userData = User.fromJson(jsonDecode(userJson));
        print('DEBUG: Loaded user from prefs: ${userData.toJson()}');
        _setUser(userData);
        _setState(userData.isVerified ? AuthState.authenticated : AuthState.needsVerification);
      } else {
        print('DEBUG: No user data in prefs');
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      print('DEBUG: Error loading user: $e');
      _setState(AuthState.unauthenticated);
    }
  }

  Future<bool> register({
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.register(
        email: email,
        phone: phone,
        password: password,
      );

      if (response.success && response.data != null) {
        _setUser(response.data);
        // Persist unverified user so we can recover email/phone on later login
        await _saveUserToPrefs(response.data!);
        _setState(AuthState.needsVerification);
        return true;
      } else {
        _setError(response.error ?? 'Registration failed');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyOTP({
    required String code,
  }) async {
    if (_user?.id == null) return false;

    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.verifyOTP(
        userId: _user!.id!,
        code: code,
      );

      if (response.success) {
        final verifiedUser = _user!.copyWith(isVerified: true);
        _setUser(verifiedUser);
        await _saveUserToPrefs(verifiedUser);
        _setState(AuthState.authenticated);
        return true;
      } else {
        _setError(response.error ?? 'OTP verification failed');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resendOTP() async {
    if (_user?.id == null) return false;

    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.resendOTP(userId: _user!.id!);

      if (response.success) {
        return true;
      } else {
        _setError(response.error ?? 'Failed to resend OTP');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.login(
        phone: phone,
        password: password,
      );

      if (response.success && response.data != null) {
        var user = response.data!;
        print('DEBUG: Login response user: ${user.toJson()}');
        
        // Always try to merge with stored user data (match by phone)
        try {
          final prefs = await SharedPreferences.getInstance();
          final savedJson = prefs.getString('user');
          if (savedJson != null) {
            final saved = User.fromJson(jsonDecode(savedJson));
            print('DEBUG: Found saved user: ${saved.toJson()}');
            
            // If phone matches, merge all missing data
            if (saved.phone == phone) {
              user = user.copyWith(
                id: user.id ?? saved.id,
                email: user.email.isNotEmpty ? user.email : saved.email,
                phone: user.phone.isNotEmpty ? user.phone : saved.phone,
              );
              print('DEBUG: Merged user data by phone: ${user.toJson()}');
            }
          }
        } catch (e) {
          print('DEBUG: Error merging user data: $e');
        }

        // Set user and state based on verification status
        _setUser(user);
        if (user.isVerified) {
          await _saveUserToPrefs(user);
          _setState(AuthState.authenticated);
        } else {
          _setState(AuthState.needsVerification);
        }
        return true;
      } else {
        _setError(response.error ?? 'Login failed');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> forgotPassword({required String phone}) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.forgotPassword(phone: phone);

      if (response.success) {
        return true;
      } else {
        _setError(response.error ?? 'Failed to send OTP');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await ApiService.resetPassword(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );

      if (response.success) {
        return true;
      } else {
        _setError(response.error ?? 'Password reset failed');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    _setError(null);
    
    try {
      // Try to logout from server if user has token
      if (_user?.token != null && _user!.token!.isNotEmpty) {
        try {
          await ApiService.logout(token: _user!.token!);
        } catch (e) {
          // Server logout failed, but continue with local logout
          print('DEBUG: Server logout failed: $e');
        }
      }
      
      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      
      // Reset state
      _setUser(null);
      _setState(AuthState.unauthenticated);
      
      print('DEBUG: Logout completed successfully');
    } catch (e) {
      print('DEBUG: Logout error: $e');
      // Even if there's an error, ensure we clear the user state
      _setUser(null);
      _setState(AuthState.unauthenticated);
      _setError('Logout completed with warnings');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _saveUserToPrefs(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(user.toJson());
      await prefs.setString('user', userJson);
    } catch (e) {
      // Handle error silently for now
    }
  }

  // Public methods for testing
  void setUser(User user) {
    _setUser(user);
  }

  Future<void> saveUserToPrefs(User user) async {
    await _saveUserToPrefs(user);
  }

  void setState(AuthState state) {
    _setState(state);
  }
}
