import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/user.dart';

class ApiService {
  // Default to Android emulator localhost, change to your server IP for production
  // Backend repository: https://github.com/ahmad-kwildy/otp-usersystem
  static const String baseUrl = "http://10.0.2.2:8080/api";
  static const Duration timeout = Duration(seconds: 30);

  static Map<String, String> get _headers => {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  static Future<ApiResponse<User>> register({
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/register");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          "email": email,
          "phone": phone,
          "password": password,
        }),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('DEBUG: Full register response: $data');
        
        // New API structure check
        if (data['success'] == true && data['data'] != null && data['data']['user'] != null) {
          // New Professional API Structure
          final userData = data['data']['user'];
          
          final user = User(
            id: userData['id'],
            email: userData['email'] ?? email,
            phone: userData['phone'] ?? phone,
            isVerified: userData['is_verified'] ?? false,
          );
          
          print('DEBUG: Parsed user from new register API: ${user.toJson()}');
          return ApiResponse.success(
            message: data['message'] ?? 'Registration successful',
            data: user,
          );
        }
        
        // Fallback for old API format or error handling
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        // Old format compatibility
        if (data['user_id'] != null || data['id'] != null) {
          final user = User(
            id: data['user_id'] ?? data['id'],
            email: email,
            phone: phone,
            isVerified: false,
          );
          return ApiResponse.success(
            message: data['message'] ?? 'Registration successful',
            data: user,
          );
        }
        
        final user = User.fromJson(data);
        return ApiResponse.success(
          message: data['message'] ?? 'Registration successful',
          data: user,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Registration failed',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<bool>> verifyOTP({
    required int userId,
    required String code,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/verify-otp");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          "user_id": userId,
          "code": code,
        }),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        return ApiResponse.success(
          message: data['message'] ?? 'OTP verified successfully',
          data: data['verified'] == true,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'OTP verification failed',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<User>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/login");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          "phone": phone,
          "password": password,
        }),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('DEBUG: Full login response: $data');
        
        // New API structure check
        if (data['success'] == true && data['data'] != null) {
          // New Professional API Structure - Verified User
          final userData = data['data']['user'];
          final authData = data['data']['authentication'];
          
          final user = User(
            id: userData['id'],
            email: userData['email'] ?? '',
            phone: userData['phone'] ?? phone,
            isVerified: userData['is_verified'] ?? true,
            token: authData['access_token'],
          );
          
          print('DEBUG: Parsed user from new API: ${user.toJson()}');
          return ApiResponse.success(
            message: data['message'] ?? 'Login successful',
            data: user,
          );
        }
        
        if (data['success'] == false && data['data'] != null && data['data']['user'] != null) {
          // New Professional API Structure - Unverified User
          final userData = data['data']['user'];
          
          final user = User(
            id: userData['id'],
            email: userData['email'] ?? '',
            phone: userData['phone'] ?? phone,
            isVerified: userData['is_verified'] ?? false,
            token: null,
          );
          
          print('DEBUG: Parsed unverified user from new API: ${user.toJson()}');
          return ApiResponse.success(
            message: data['message'] ?? 'OTP sent',
            data: user,
          );
        }
        
        // Fallback for old API format
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        // Old format compatibility
        final user = User.fromJson(data);
        return ApiResponse.success(
          message: data['message'] ?? 'Login processed',
          data: user,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Login failed',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<bool>> forgotPassword({
    required String phone,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/forgot-password");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({"phone": phone}),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        return ApiResponse.success(
          message: data['message'] ?? 'OTP sent successfully',
          data: true,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to send OTP',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<bool>> resendOTP({
    required int userId,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/resend-otp");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({"user_id": userId}),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(
          message: data['message'] ?? 'OTP sent successfully',
          data: true,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to send OTP',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<User>> getUserProfile({
    required String token,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/profile");
      final response = await http.get(
        url,
        headers: {
          ..._headers,
          "Authorization": "Bearer $token",
        },
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        final user = User.fromJson(data);
        return ApiResponse.success(
          message: 'Profile loaded successfully',
          data: user,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to load profile',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<bool>> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/reset-password");
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          "phone": phone,
          "code": code,
          "password": newPassword,
        }),
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['error'] != null) {
          return ApiResponse.error(error: data['error']);
        }
        
        return ApiResponse.success(
          message: data['message'] ?? 'Password reset successfully',
          data: true,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Password reset failed',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }

  static Future<ApiResponse<bool>> logout({
    required String token,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/logout");
      final response = await http.post(
        url,
        headers: {
          ..._headers,
          "Authorization": "Bearer $token",
        },
      ).timeout(timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(
          message: data['message'] ?? 'Logged out successfully',
          data: true,
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Logout failed',
        );
      }
    } on SocketException {
      return ApiResponse.error(error: 'No internet connection');
    } on http.ClientException {
      return ApiResponse.error(error: 'Network error occurred');
    } catch (e) {
      return ApiResponse.error(error: 'An unexpected error occurred');
    }
  }
}
